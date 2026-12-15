
require("dotenv").config();

const express = require("express");
const cors = require("cors");
const db = require("./src/config/db");

const studentRoutes = require("./src/modules/students/student.routes");
const authRoutes = require("./src/modules/auth/auth.routes");
const errorHandler = require("./src/middleware/errorHandler");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", async (req, res, next) => {
    try {
        const [[row]] = await db.query("SELECT DATABASE() AS database_name");
        res.json({
            success: true,
            message: "Collegio Santo Antonio Maria Zaccaria API is running",
            database: row.database_name
        });
    } catch (error) {
        next(error);
    }
});

app.use("/api/students", studentRoutes);
app.use("/api/auth", authRoutes);

app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: "API endpoint not found"
    });
});

app.use(errorHandler);

const PORT = process.env.PORT || 5000;

async function startServer() {
    try {
        const [[row]] = await db.query("SELECT DATABASE() AS database_name");
        app.listen(PORT, "0.0.0.0", () => {
            console.log(
                `Server running on port ${PORT}; connected to database ${row.database_name}`
            );
        });
    } catch (error) {
        console.error("Database connection failed:", error.message);
        await db.end();
        process.exitCode = 1;
    }
}

startServer();
