const bcrypt = require("bcrypt");
const db = require("../config/database");
const { generateToken } = require("../services/jwtService");

exports.login = async (req, res) => {
    try{
        const { email, password } = req.body;

        const result = await db.query(
            'SELECT * FROM users WHERE email = $1 LIMIT 1',
            [email]
        );

        const rows =  result.rows;

        if (rows.length === 0 || rows[0].role !== "ADMIN") {
            return res.status(401).json({ message: "Invalid email or password" });
        }

        const admin = rows[0];

        // console.log(password);
        // console.log(admin.password);
        // console.log(admin.name);
        const match = await bcrypt.compare(password, admin.password);
        if (!match) return res.status(401).json({ message: "Invalid credentials" });

        const token = generateToken(admin);

        return res.json({ 
            token,
            user: {
                id: admin.user_id,
                email: admin.email,
                role: admin.role,
                name: admin.name,
            }
         });
    } catch(err) {
        console.error(err);
        res.status(500).json({message: "Server error!!"});
    }
};
