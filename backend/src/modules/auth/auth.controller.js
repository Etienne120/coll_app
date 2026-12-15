const crypto = require("node:crypto");
const { promisify } = require("node:util");
const db = require("../../config/db");

const scrypt = promisify(crypto.scrypt);
let schemaPromise;

async function ensureAuthTables() {
    if (!schemaPromise) {
        schemaPromise = (async () => {
            await db.query(`
                CREATE TABLE IF NOT EXISTS accounts (
                    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
                    name VARCHAR(120) NOT NULL,
                    email VARCHAR(254) NOT NULL UNIQUE,
                    password_salt CHAR(32) NOT NULL,
                    password_hash CHAR(128) NOT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            `);
            await db.query(`
                CREATE TABLE IF NOT EXISTS account_sessions (
                    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
                    account_id INT NOT NULL,
                    token_hash CHAR(64) NOT NULL UNIQUE,
                    expires_at TIMESTAMP NOT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    FOREIGN KEY (account_id) REFERENCES accounts(id)
                        ON DELETE CASCADE
                )
            `);
        })();
    }

    try {
        await schemaPromise;
    } catch (error) {
        schemaPromise = null;
        throw error;
    }
}

function hashToken(token) {
    return crypto.createHash("sha256").update(token).digest("hex");
}

async function createSession(accountId) {
    const token = crypto.randomBytes(32).toString("hex");
    await db.query(
        `INSERT INTO account_sessions (account_id, token_hash, expires_at)
         VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 12 HOUR))`,
        [accountId, hashToken(token)]
    );
    return token;
}

function sendAccount(res, status, account, token) {
    res.status(status).json({
        success: true,
        data: {
            id: account.id,
            name: account.name,
            email: account.email,
            token
        }
    });
}

exports.register = async (req, res, next) => {
    const body = req.body || {};
    const name = typeof body.name === "string" ? body.name.trim() : "";
    const email = typeof body.email === "string"
        ? body.email.trim().toLowerCase()
        : "";
    const password = typeof body.password === "string"
        ? body.password
        : "";

    if (!name || name.length > 120 || !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)
        || password.length < 8 || password.length > 128) {
        return res.status(400).json({
            success: false,
            message: "Enter a name, valid email, and password of 8 to 128 characters"
        });
    }

    let connection;
    let transactionStarted = false;
    try {
        await ensureAuthTables();
        connection = await db.getConnection();
        await connection.beginTransaction();
        transactionStarted = true;

        const salt = crypto.randomBytes(16).toString("hex");
        const passwordHash = await scrypt(password, salt, 64);
        const [result] = await connection.query(
            `INSERT INTO accounts (name, email, password_salt, password_hash)
             VALUES (?, ?, ?, ?)`,
            [name, email, salt, passwordHash.toString("hex")]
        );
        const token = crypto.randomBytes(32).toString("hex");
        await connection.query(
            `INSERT INTO account_sessions (account_id, token_hash, expires_at)
             VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 12 HOUR))`,
            [result.insertId, hashToken(token)]
        );
        await connection.commit();
        transactionStarted = false;

        sendAccount(res, 201, { id: result.insertId, name, email }, token);
    } catch (error) {
        if (connection && transactionStarted) {
            try {
                await connection.rollback();
            } catch (rollbackError) {
                console.error(rollbackError);
            }
        }
        next(error);
    } finally {
        if (connection) connection.release();
    }
};

exports.login = async (req, res, next) => {
    const body = req.body || {};
    const email = typeof body.email === "string"
        ? body.email.trim().toLowerCase()
        : "";
    const password = typeof body.password === "string"
        ? body.password
        : "";

    if (!email || !password) {
        return res.status(400).json({
            success: false,
            message: "Email and password are required"
        });
    }

    try {
        await ensureAuthTables();
        const [rows] = await db.query(
            `SELECT id, name, email, password_salt, password_hash
             FROM accounts WHERE email = ?`,
            [email]
        );

        if (rows.length === 0) {
            return res.status(401).json({
                success: false,
                message: "Email or password is incorrect"
            });
        }

        const account = rows[0];
        const passwordHash = await scrypt(password, account.password_salt, 64);
        const storedHash = Buffer.from(account.password_hash, "hex");
        if (storedHash.length !== passwordHash.length
            || !crypto.timingSafeEqual(storedHash, passwordHash)) {
            return res.status(401).json({
                success: false,
                message: "Email or password is incorrect"
            });
        }

        const token = await createSession(account.id);
        sendAccount(res, 200, account, token);
    } catch (error) {
        next(error);
    }
};

exports.logout = async (req, res, next) => {
    try {
        const token = req.get("authorization")?.replace(/^Bearer\s+/i, "");
        if (token) {
            await db.query(
                "DELETE FROM account_sessions WHERE token_hash = ?",
                [hashToken(token)]
            );
        }
        res.json({ success: true });
    } catch (error) {
        next(error);
    }
};

exports.hashToken = hashToken;
exports.ensureAuthTables = ensureAuthTables;
