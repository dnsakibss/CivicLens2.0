using System.Data;
using System.Data.SqlClient;

namespace CivicLens
{
    /// <summary>
    /// The one rule for who may use a complaint's chat: the citizen who submitted it,
    /// the officer or journalist currently assigned to it, admins and moderators.
    /// </summary>
    internal static class ChatAccess
    {
        private const string Sql = @"
            SELECT COUNT(1)
            FROM Users u
            JOIN Roles r ON r.RoleId = u.RoleId
            WHERE u.UserId = @uid
              AND (
                    r.RoleName IN ('Admin', 'Moderator')
                    OR EXISTS (
                        SELECT 1 FROM Complaints c
                        WHERE c.ComplaintId = @cid AND c.CreatedByUserId = @uid
                    )
                    OR EXISTS (
                        SELECT 1 FROM Assignments a
                        WHERE a.ComplaintId = @cid AND a.AssigneeUserId = @uid AND a.IsActive = 1
                    )
                  )";

        /// <summary>
        /// The role is read from the database rather than passed in by the calling form.
        /// Throws if the check can't be made; callers must treat that as "no access".
        /// </summary>
        public static bool IsAllowed(SqlConnection con, int complaintId, int userId)
        {
            if (complaintId <= 0 || userId <= 0) return false;

            bool openedHere = con.State != ConnectionState.Open;
            if (openedHere) con.Open();
            try
            {
                using (var cmd = new SqlCommand(Sql, con))
                {
                    cmd.Parameters.AddWithValue("@cid", complaintId);
                    cmd.Parameters.AddWithValue("@uid", userId);
                    return (int)cmd.ExecuteScalar() > 0;
                }
            }
            finally
            {
                if (openedHere) con.Close();
            }
        }
    }
}
