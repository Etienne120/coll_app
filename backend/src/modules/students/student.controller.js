const db = require("../../config/db");

// GET ALL STUDENTS
exports.getStudents = async (req, res, next) => {
    try {
        const [students] = await db.query(
            "SELECT * FROM students ORDER BY id DESC"
        );

        res.json({
            success: true,
            data: students
        });
    } catch (error) {
        next(error);
    }
};

// GET ONE STUDENT
exports.getStudent = async (req, res, next) => {
    try {
        const [rows] = await db.query(
            "SELECT * FROM students WHERE id = ?",
            [req.params.id]
        );

        if (rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: "Student not found"
            });
        }

        res.json({
            success: true,
            data: rows[0]
        });
    } catch (error) {
        next(error);
    }
};

// POST: ADD STUDENT
exports.createStudent = async (req, res, next) => {
    try {
        const { name, email, phone } = req.body;

        if (!name || !email || !phone) {
            return res.status(400).json({
                success: false,
                message: "All fields are required"
            });
        }

        const [result] = await db.query(
            "INSERT INTO students (name, email, phone) VALUES (?, ?, ?)",
            [name, email, phone]
        );

        res.status(201).json({
            success: true,
            message: "Student registered successfully",
            id: result.insertId
        });
    } catch (error) {
        next(error);
    }
};

// PUT: UPDATE ALL INFORMATION
exports.updateStudent = async (req, res, next) => {
    try {
        const { name, email, phone } = req.body;

        if (!name || !email || !phone) {
            return res.status(400).json({
                success: false,
                message: "All fields are required for PUT"
            });
        }

        const [result] = await db.query(
            `UPDATE students
             SET name = ?, email = ?, phone = ?
             WHERE id = ?`,
            [name, email, phone, req.params.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: "Student not found"
            });
        }

        res.json({
            success: true,
            message: "Student updated successfully"
        });
    } catch (error) {
        next(error);
    }
};

// PATCH: UPDATE PART OF INFORMATION
exports.patchStudent = async (req, res, next) => {
    try {
        const allowedFields = ["name", "email", "phone"];

        const fields = Object.keys(req.body).filter(
            key => allowedFields.includes(key)
        );

        if (fields.length === 0) {
            return res.status(400).json({
                success: false,
                message: "Provide at least one valid field"
            });
        }

        const values = fields.map(key => req.body[key]);

        const sqlFields = fields.map(
            field => `${field} = ?`
        ).join(", ");

        const [result] = await db.query(
            `UPDATE students SET ${sqlFields} WHERE id = ?`,
            [...values, req.params.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: "Student not found"
            });
        }

        res.json({
            success: true,
            message: "Student information changed successfully"
        });
    } catch (error) {
        next(error);
    }
};

// DELETE STUDENT
exports.deleteStudent = async (req, res, next) => {
    try {
        const [result] = await db.query(
            "DELETE FROM students WHERE id = ?",
            [req.params.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: "Student not found"
            });
        }

        res.json({
            success: true,
            message: "Student deleted successfully"
        });
    } catch (error) {
        next(error);
    }
};