const db = require("../../config/db");
const { hashToken, ensureAuthTables } = require("./auth.controller");

module.exports = async (req, res, next) => {
    const authorization = req.get("authorization") || "";
    const token = authorization.match(/^Bearer\s+(.+)$/i)?.[1];

    if (!token) {
        return res.status(401).json({
            success: false,
            message: "Please sign in to continue"
        });
    }

    try {
        await ensureAuthTables();
        const [rows] = await db.query(
            `SELECT a.id, a.name, a.email
             FROM account_sessions s
             JOIN accounts a ON a.id = s.account_id
             WHERE s.token_hash = ? AND s.expires_at > NOW()`,
            [hashToken(token)]
        );

        if (rows.length === 0) {
            return res.status(401).json({
                success: false,
                message: "Your session has expired. Please sign in again"
            });
        }

        req.account = rows[0];
        next();
    } catch (error) {
        next(error);
    }
};
