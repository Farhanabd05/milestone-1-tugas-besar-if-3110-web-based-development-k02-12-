const jwt = require("jsonwebtoken");

module.exports = (req, res, next) => {
    // 1. Ambil header
    const auth = req.headers['authorization'] || req.headers['Authorization'];
    if(!auth) return res.status(401).json({message:'missing token'});

    // 2. Split "Bearer <token>"
    const token = auth.split(" ")[1];
    if (!token) return res.status(401).json({message:'missing token'});

    try{
        // 3. Verify token
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.user = decoded; 
        next();
    } catch(e){
        console.error("JWT Error:", e.message); 
        return res.status(401).json({message:'invalid or expired token'});
    }
}