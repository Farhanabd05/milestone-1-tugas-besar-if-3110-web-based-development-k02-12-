const jwt = require("jsonwebtoken");

exports.generateToken = (admin) =>{
    return jwt.sign(
        { user_id: admin.user_id, email: admin.email, role:'ADMIN'},
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES}
    )
}