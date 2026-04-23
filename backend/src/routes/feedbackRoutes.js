const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// POST /api/feedback - Submit new feedback
router.post('/', auth, async (req, res) => {
    const { q1, q2, q3, q4, q5, comment } = req.body;
    const userId = req.user.id; // Correct property from JWT decoded in auth.js

    try {
        // We use the exact table name used by the web admin panel
        const [result] = await db.execute(
            `INSERT INTO customer_feedbacks 
            (user_id, q1_rating, q2_rating, q3_rating, q4_rating, q5_rating, text_feedback) 
            VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [userId, q1, q2, q3, q4, q5, comment || '']
        );

        res.status(201).json({ 
            message: 'Feedback received! Protocol complete.', 
            feedbackId: result.insertId 
        });
    } catch (err) {
        console.error('🔴 [BACKEND] Feedback submission failed:', err.message);
        res.status(500).json({ message: 'Sync failed: ' + err.message });
    }
});

module.exports = router;
