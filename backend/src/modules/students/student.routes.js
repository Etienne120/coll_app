const express = require("express");

const router = express.Router();

const student = require("./student.controller");
const requireAuth = require("../auth/auth.middleware");

router.use(requireAuth);
router.get("/", student.getStudents);

router.get("/:id", student.getStudent);

router.post("/", student.createStudent);

router.put("/:id", student.updateStudent);

router.patch("/:id", student.patchStudent);

router.delete("/:id", student.deleteStudent);

module.exports = router;