using System;
using System.Security.Cryptography;

namespace CivicLens
{
    /// <summary>
    /// Hashes passwords with PBKDF2-SHA256.
    /// Stored format: PBKDF2$iterations$salt$hash (salt and hash are Base64).
    /// </summary>
    internal static class PasswordHasher
    {
        private const string Prefix = "PBKDF2$";
        private const int Iterations = 200000;
        private const int SaltSize = 16;
        private const int HashSize = 32;

        public static string Hash(string password)
        {
            var salt = new byte[SaltSize];
            using (var rng = RandomNumberGenerator.Create())
                rng.GetBytes(salt);

            byte[] hash = Derive(password, salt, Iterations);
            return Prefix + Iterations + "$" + Convert.ToBase64String(salt) + "$" + Convert.ToBase64String(hash);
        }

        /// <summary>
        /// Checks a password against a stored value. Accounts created before hashing
        /// was added still hold plain text, so those are compared directly.
        /// </summary>
        public static bool Verify(string password, string stored)
        {
            if (password == null || string.IsNullOrEmpty(stored)) return false;

            if (!IsHashed(stored))
                return string.Equals(password, stored, StringComparison.Ordinal);

            string[] parts = stored.Split('$');
            if (parts.Length != 4 || !int.TryParse(parts[1], out int iterations) || iterations <= 0)
                return false;

            try
            {
                byte[] salt = Convert.FromBase64String(parts[2]);
                byte[] expected = Convert.FromBase64String(parts[3]);
                if (salt.Length < 8 || expected.Length != HashSize) return false;
                return FixedTimeEquals(Derive(password, salt, iterations), expected);
            }
            catch (FormatException)
            {
                return false;
            }
        }

        public static bool IsHashed(string stored) =>
            stored != null && stored.StartsWith(Prefix, StringComparison.Ordinal);

        private static byte[] Derive(string password, byte[] salt, int iterations)
        {
            using (var kdf = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
                return kdf.GetBytes(HashSize);
        }

        private static bool FixedTimeEquals(byte[] a, byte[] b)
        {
            int diff = a.Length ^ b.Length;
            for (int i = 0; i < a.Length && i < b.Length; i++)
                diff |= a[i] ^ b[i];
            return diff == 0;
        }
    }
}
