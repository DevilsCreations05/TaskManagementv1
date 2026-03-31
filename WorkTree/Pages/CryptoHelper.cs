using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Web.Configuration;

namespace WorkTree.Pages
{
    public static class CryptoHelper
    {
        private static string GetEncryptionKey()
        {
            string encryptionKey = WebConfigurationManager.AppSettings["EncryptionKey"];

            // Ensure the key length is exactly 32 bytes (256 bits) for AES
            if (encryptionKey.Length < 32)
            {
                // Pad the key with zeros or any other character to make it 32 characters long
                encryptionKey = encryptionKey.PadRight(32, '0');
            }
            else if (encryptionKey.Length > 32)
            {
                // Trim the key if it's longer than 32 characters
                encryptionKey = encryptionKey.Substring(0, 32);
            }

            return encryptionKey;
        }

        public static string Encrypt(string plainText)
        {
            string encryptionKey = GetEncryptionKey();
            using (Aes aes = Aes.Create())
            {
                aes.Key = Encoding.UTF8.GetBytes(encryptionKey);

                // Generate a random IV
                aes.GenerateIV();
                byte[] iv = aes.IV;

                ICryptoTransform encryptor = aes.CreateEncryptor(aes.Key, iv);

                using (MemoryStream ms = new MemoryStream())
                {
                    // Prepend IV to the output
                    ms.Write(iv, 0, iv.Length);

                    using (CryptoStream cs = new CryptoStream(ms, encryptor, CryptoStreamMode.Write))
                    {
                        using (StreamWriter writer = new StreamWriter(cs))
                        {
                            writer.Write(plainText);
                        }
                    }

                    return Convert.ToBase64String(ms.ToArray());
                }
            }
        }

        public static string Decrypt(string cipherText)
        {
            string encryptionKey = GetEncryptionKey();
            byte[] fullCipher = Convert.FromBase64String(cipherText);

            using (Aes aes = Aes.Create())
            {
                aes.Key = Encoding.UTF8.GetBytes(encryptionKey);

                // Extract the IV from the start of the cipherText
                byte[] iv = new byte[aes.BlockSize / 8];
                Array.Copy(fullCipher, 0, iv, 0, iv.Length);

                ICryptoTransform decryptor = aes.CreateDecryptor(aes.Key, iv);

                using (MemoryStream ms = new MemoryStream(fullCipher, iv.Length, fullCipher.Length - iv.Length))
                {
                    using (CryptoStream cs = new CryptoStream(ms, decryptor, CryptoStreamMode.Read))
                    {
                        using (StreamReader reader = new StreamReader(cs))
                        {
                            return reader.ReadToEnd();
                        }
                    }
                }
            }
        }

        // URL-safe versions
        public static string EncryptForUrl(string plainText)
        {
            string base64 = Encrypt(plainText);

            // Replace '+' with '-' and '/' with '_', remove padding '=' to make it URL-safe
            return base64.Replace('+', '-').Replace('/', '_').Replace("=", "");
        }

        public static string DecryptFromUrl(string encodedInput)
        {
            string base64 = encodedInput.Replace('-', '+').Replace('_', '/');

            // Add padding back if needed (Base64 strings should be divisible by 4)
            switch (base64.Length % 4)
            {
                case 2: base64 += "=="; break;
                case 3: base64 += "="; break;
            }

            return Decrypt(base64);
        }
    }

}