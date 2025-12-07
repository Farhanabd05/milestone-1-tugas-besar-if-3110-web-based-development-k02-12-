const express = require("express");
const router = express.Router();

const adminController = require("../controllers/adminController");
const verifyJWT = require("../middleware/verifyJWT");

router.post("/login", adminController.login);

router.get("/dashboard", verifyJWT, (req, res) => {
    res.json({ message: "Authenticated", admin: req.admin });
});

// // deprecated
// router.get("/:id", verifyJWT, async (req, res) => {
//     const adminId = req.params.id;

//     try {
//         const result = await adminController.getAdminById(adminId);
//         if (!result) return res.status(404).json({ message: "Admin not found" });

//         res.json({ admin: result });
//     } catch (err) {
//         console.error(err);
//         res.status(500).json({ message: "Server error" });
//     }
// });

// Ambil user dan featurenya
router.get("/users", verifyJWT, async (req, res) => {
    try {
        const users = await adminController.getAllUsersWithFeatures();
        res.json({ users });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: "Server error" });
    }
});

module.exports = router;
