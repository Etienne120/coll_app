
require("dotenv").config();

const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
    res.json({
        success: true,
        message: "Mobile API is running"
    });
});

app.get("/api/users", (req, res) => {
    res.json({
        success: true,
        message: "Users API is working"
    });
});

module.exports = app;