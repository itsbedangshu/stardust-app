const db = require('../config/db');

/**
 * Service to handle in-app notifications.
 */
class NotificationService {
    /**
     * Create a new notification for a user.
     * @param {number} userId - ID of the user to notify.
     * @param {string} title - Title of the notification.
     * @param {string} message - Content of the notification.
     * @param {string} type - Type (SECURITY, VAULT, NOMINEE, SUCCESSION, SYSTEM).
     * @param {object} [data] - Optional JSON data.
     */
    static async createNotification(userId, title, message, type = 'SYSTEM', data = null) {
        try {
            await db.execute(
                'INSERT INTO notifications (user_id, title, message, type, data) VALUES (?, ?, ?, ?, ?)',
                [userId, title, message, type, data ? JSON.stringify(data) : null]
            );
            console.log(`🔔 [NOTIFICATION]: Sent to user ${userId} - ${title}`);
        } catch (error) {
            console.error('❌ [NOTIFICATION ERROR]:', error);
        }
    }

    /**
     * Get all notifications for a user.
     */
    static async getNotifications(userId) {
        const [rows] = await db.execute(
            'SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC LIMIT 50',
            [userId]
        );
        return rows;
    }

    /**
     * Mark a notification as read.
     */
    static async markAsRead(notificationId, userId) {
        await db.execute(
            'UPDATE notifications SET is_read = 1 WHERE notification_id = ? AND user_id = ?',
            [notificationId, userId]
        );
    }

    /**
     * Mark all notifications as read for a user.
     */
    static async markAllRead(userId) {
        await db.execute(
            'UPDATE notifications SET is_read = 1 WHERE user_id = ?',
            [userId]
        );
    }

    /**
     * Delete a notification.
     */
    static async deleteNotification(notificationId, userId) {
        await db.execute(
            'DELETE FROM notifications WHERE notification_id = ? AND user_id = ?',
            [notificationId, userId]
        );
    }
}

module.exports = NotificationService;
