const jwt = require('jsonwebtoken');

const auth = async (req, res, next) => {
    const token = req.header('Authorization')?.replace('Bearer ', '');

    if (!token) {
        return res.status(401).json({ message: 'No token, authorization denied' });
    }

    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.user = decoded;
        
        // Handle Vault Context Switching (Nominee Proxy Access)
        const vaultContext = req.header('x-vault-context');
        req.vaultUserId = decoded.id; // Default to self

        if (vaultContext && vaultContext !== 'null' && vaultContext !== String(decoded.id)) {
            const targetUserId = parseInt(vaultContext);
            const db = require('../config/db');

            // Verify if this user is a verified nominee AND has an APPROVED claim for the target
            const [rows] = await db.execute(`
                SELECT n.nominee_id 
                FROM nominees n
                JOIN succession_requests sr ON n.user_id = sr.user_id AND n.nominee_id = sr.nominee_id
                WHERE n.user_id = ? AND n.linked_user_id = ? AND n.is_verified = 1 AND sr.status = 'APPROVED'
            `, [targetUserId, decoded.id]);

            if (rows.length > 0) {
                req.vaultUserId = targetUserId;
                req.isProxyAccess = true;

                // Enforce read-only access for proxy users
                if (req.method !== 'GET') {
                    return res.status(403).json({ 
                        success: false, 
                        message: 'View-only privilege: You cannot modify assets in an inherited vault.' 
                    });
                }
            } else {
                // Return 403 but allow requested data if it's their own? 
                // No, explicitly requested context failed.
                return res.status(403).json({ message: 'Unauthorized access to target vault' });
            }
        }

        next();
    } catch (err) {
        res.status(401).json({ message: 'Token is not valid' });
    }
};

module.exports = { auth };
