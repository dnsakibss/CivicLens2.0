using System.Configuration;

namespace CivicLens
{
    /// <summary>
    /// Reads the database connection string from App.config, the one place to change it.
    /// </summary>
    internal static class Db
    {
        public static string ConnectionString
        {
            get
            {
                var setting = ConfigurationManager.ConnectionStrings["CivicLensDB"];
                if (setting == null || string.IsNullOrWhiteSpace(setting.ConnectionString))
                    throw new ConfigurationErrorsException("App.config has no connection string named CivicLensDB.");
                return setting.ConnectionString;
            }
        }
    }
}
