using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Text;

namespace WorkTree.Helpers
{
    public class DbParam
    {
        public string Name { get; set; }
        public object Value { get; set; }
        public DbType Type { get; set; }

        public DbParam(string name, DbType type, object value)
        {
            Name = name;
            Type = type;
            Value = value;
        }
        public static object ConvertToDbType(DbType columnDataType, object value)
        {
            if (value == DBNull.Value || value == null)
            {
                return DBNull.Value;
            }

            // Handle empty strings for numeric types
            if (value is string strValue && string.IsNullOrEmpty(strValue))
            {
                switch (columnDataType)
                {
                    case DbType.Int32:
                    case DbType.Decimal:
                        return DBNull.Value; // Or return 0 for int/decimal: return 0; 
                    case DbType.DateTime:
                        return DBNull.Value; // Or return a default date: return DateTime.MinValue; 
                    default:
                        return DBNull.Value;
                }
            }

            switch (columnDataType)
            {
                case DbType.Int32:
                    return Convert.ToInt32(value);
                case DbType.Decimal:
                    return Convert.ToDecimal(value);
                case DbType.DateTime:
                    return Convert.ToDateTime(value);
                case DbType.String:
                    return Convert.ToString(value);
                case DbType.Boolean:
                    return ConvertToBoolean(value);
                default:
                    return value; // Return the value as is for other types
            }
        }
        private static bool ConvertToBoolean(object value)
        {
            if (value == null || value == DBNull.Value)
                return false;

            if (value is bool)
                return (bool)value;

            string strValue = value.ToString().ToLower();

            return strValue == "true" || strValue == "1";
        }
        public static List<ColumnMetadata> GetTableMetadata(string tableName)
        {
            string query = @"
            SELECT 
                col.name AS ColumnName,
                type.name AS DataType,
                col.is_identity AS IsIdentity
            FROM sys.columns col
            INNER JOIN sys.types type ON col.user_type_id = type.user_type_id
            WHERE col.object_id = OBJECT_ID(@fullTableName)
            ORDER BY col.column_id";

            // If you're passing just table name without schema, prefix with dbo.
            string fullTableName = tableName.Contains(".") ? tableName : "dbo." + tableName;

            var dt = Db.GetQueryTable(query, new DbParam[]
            {
            new DbParam("fullTableName", DbType.String, fullTableName)
            });

            var columns = new List<ColumnMetadata>();
            foreach (DataRow row in dt.Rows)
            {
                columns.Add(new ColumnMetadata
                {
                    ColumnName = row["ColumnName"].ToString(),
                    DataType = MapToDbType(row["DataType"].ToString()),
                    IsIdentity = Convert.ToBoolean(row["IsIdentity"])
                });
            }

            return columns;
        }

        private static DbType MapToDbType(string sqlType)
        {
            switch (sqlType.ToLowerInvariant())
            {
                case "int": return DbType.Int32;
                case "bigint": return DbType.Int64;
                case "smallint": return DbType.Int16;
                case "tinyint": return DbType.Byte;
                case "bit": return DbType.Boolean;
                case "decimal":
                case "numeric": return DbType.Decimal;
                case "float": return DbType.Double;
                case "real": return DbType.Single;
                case "date":
                case "datetime":
                case "datetime2":
                case "smalldatetime": return DbType.DateTime;
                case "varchar":
                case "nvarchar":
                case "char":
                case "nchar":
                case "text":
                case "ntext": return DbType.String;
                case "uniqueidentifier": return DbType.Guid;
                case "varbinary":
                case "binary": return DbType.Binary;
                default: return DbType.String;
            }
        }
    }
    public class ColumnMetadata
    {
        public string ColumnName { get; set; }
        public DbType DataType { get; set; }
        public bool IsIdentity { get; set; }
        public bool IsNullable { get; set; }
        public int? MaxLength { get; set; }
    }


    

    public static class DbHelper
    {
        public static SqlParameter[] ToSqlParameters(DbParam[] dbParams)
        {
            return dbParams.Select(p =>
            {
                var param = new SqlParameter(p.Name, p.Value ?? DBNull.Value);
                param.DbType = p.Type;
                return param;
            }).ToArray();
        }
    }

    public static class Db
    {
        public static string _connStr = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        public static void ExecuteNonQuery(string storedProcedure, DbParam[] parameters)
        {
            using (SqlConnection conn = new SqlConnection(_connStr))
            using (SqlCommand cmd = new SqlCommand(storedProcedure, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null)
                    cmd.Parameters.AddRange(DbHelper.ToSqlParameters(parameters));

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public static object ExecuteScalar(string storedProcedure, DbParam[] parameters = null)
        {
            using (SqlConnection conn = new SqlConnection(_connStr))
            using (SqlCommand cmd = new SqlCommand(storedProcedure, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddRange(DbHelper.ToSqlParameters(parameters));
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }

        public static DataTable GetDataTable(string storedProcedure, DbParam[] parameters = null)
        {
            using (SqlConnection conn = new SqlConnection(_connStr))
            using (SqlCommand cmd = new SqlCommand(storedProcedure, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddRange(DbHelper.ToSqlParameters(parameters));
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    return dt;
                }
            }
        }
        public static DataTable GetUserRoles(string username)
        {
            string query = @"
        SELECT R.RoleID, R.RoleName
        FROM tbl_UserRole UR
        JOIN tbl_Roles R ON UR.RoleID = R.RoleID
        WHERE UR.EmployeeID = @EmpId";

            using (SqlConnection conn = new SqlConnection(_connStr))
            {
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@EmpId", username);
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static DataTable GetQueryTable(string sqlQuery, DbParam[] parameters = null)
        {
            using (SqlConnection conn = new SqlConnection(_connStr))
            using (SqlCommand cmd = new SqlCommand(sqlQuery, conn))
            {
                cmd.CommandType = CommandType.Text;

                if (parameters != null)
                    cmd.Parameters.AddRange(DbHelper.ToSqlParameters(parameters));

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    return dt;
                }
            }
        }
        public static void ExecuteQueryNonQuery(string sqlQuery, DbParam[] parameters = null)
        {
            using (SqlConnection conn = new SqlConnection(_connStr))
            using (SqlCommand cmd = new SqlCommand(sqlQuery, conn))
            {
                // Set the CommandType to Text because it's a raw SQL query
                cmd.CommandType = CommandType.Text;

                // Add parameters if provided
                if (parameters != null)
                {
                    cmd.Parameters.AddRange(DbHelper.ToSqlParameters(parameters));
                }

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public static DataSet GetDataSet(string storedProcedure, DbParam[] parameters = null)
        {
            using (SqlConnection conn = new SqlConnection(_connStr))
            using (SqlCommand cmd = new SqlCommand(storedProcedure, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if(parameters!=null)
                cmd.Parameters.AddRange(DbHelper.ToSqlParameters(parameters));
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataSet ds = new DataSet();
                    da.Fill(ds);
                    return ds;
                }
            }
        }
    }

}