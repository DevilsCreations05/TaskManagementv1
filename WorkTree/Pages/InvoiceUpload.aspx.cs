using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Xml;

namespace WorkTree.Pages
{
    public partial class InvoiceUpload : Page
    {
        protected void btnUpload_Click(object sender, EventArgs e)
        {
            if (fileUpload.HasFile)
            {
                try
                {
                    XmlDocument xmlDoc = new XmlDocument();
                    xmlDoc.Load(fileUpload.PostedFile.InputStream);
                    DataTable dt = new DataTable();
                    dt.Columns.Add("Description");
                    dt.Columns.Add("Quantity", typeof(int));
                    dt.Columns.Add("Unit Price (JOD)", typeof(decimal));
                    dt.Columns.Add("Amount (JOD)", typeof(decimal));
                    dt.Columns.Add("Tax Amount (JOD)", typeof(decimal));
                    dt.Columns.Add("Total (JOD)", typeof(decimal));

                    XmlNamespaceManager ns = new XmlNamespaceManager(xmlDoc.NameTable);
                    ns.AddNamespace("cbc", "urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2");
                    ns.AddNamespace("cac", "urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2");

                    XmlNodeList invoiceLines = xmlDoc.SelectNodes("//cac:InvoiceLine", ns);
                    decimal totalAmount = 0, totalTax = 0, totalPayable = 0;
                    int totalQuantity = 0;

                    foreach (XmlNode line in invoiceLines)
                    {
                        string itemName = line.SelectSingleNode("cac:Item/cbc:Name", ns)?.InnerText;
                        int quantity = int.Parse(line.SelectSingleNode("cbc:InvoicedQuantity", ns)?.InnerText ?? "0");
                        decimal unitPrice = decimal.Parse(line.SelectSingleNode("cac:Price/cbc:PriceAmount", ns)?.InnerText ?? "0");
                        decimal amount = decimal.Parse(line.SelectSingleNode("cbc:LineExtensionAmount", ns)?.InnerText ?? "0");
                        decimal taxAmount = decimal.Parse(line.SelectSingleNode("cac:TaxTotal/cbc:TaxAmount", ns)?.InnerText ?? "0");
                        decimal total = amount + taxAmount;

                        dt.Rows.Add(itemName, quantity, unitPrice, amount, taxAmount, total);
                        totalQuantity += quantity;
                        totalAmount += amount;
                        totalTax += taxAmount;
                        totalPayable += total;
                    }

                    dt.Rows.Add("Total", totalQuantity, DBNull.Value, totalAmount, totalTax, totalPayable);
                    gridInvoice.DataSource = dt;
                    gridInvoice.DataBind();
                }
                catch (Exception ex)
                {
                    // Handle errors
                }
            }
        }
    }
}
