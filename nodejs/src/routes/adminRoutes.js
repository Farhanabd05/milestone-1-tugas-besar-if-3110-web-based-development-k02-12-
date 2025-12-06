const express = require("express");
const router = express.Router();

const adminController = require("../controllers/adminController");
const verifyJWT = require("../middleware/verifyJWT");

router.post("/login", adminController.login);

// untuk testing
router.get("/test", verifyJWT, (req, res) => {
    res.json({ message: "Authenticated", admin: req.admin });
});

module.exports = router;
