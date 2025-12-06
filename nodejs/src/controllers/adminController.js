const bcrypt = require("bcrypt");
const db = require("../config/database");
const { generateToken } = require("../services/jwtService");

exports.login = async (req, res) => {
    try{
        const { email, password } = req.body;

        const [rows] = await db.query(
            "SELECT * FROM users WHERE email = ? LIMIT 1",
            [email]
        );

        if (rows.length === 0 || rows[0].user_role !== "ADMIN") {
            return res.status(401).json({ message: "Invalid email or password" });
        }

        const admin = rows[0];

        const match = await bcrypt.compare(password, admin.password);
        if (!match) return res.status(401).json({ message: "Invalid credentials" });

        const token = generateToken(admin);

        return res.json({ token });
    } catch(err) {
        console.error(err);
        res.status(500).json({message: "Server error"});
    }
};
