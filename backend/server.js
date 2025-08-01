const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');

const app = express();
const PORT = 3001;

app.use(cors());
app.use(express.json());

// Thiết lập kết nối CSDL
const db = mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: 'admin123',
    database: 'school_mate',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
});

// Kiểm tra kết nối MySQL khi khởi động
(async () => {
    try {
        const connection = await db.getConnection();
        console.log("✅ Kết nối MySQL thành công");
        connection.release();
    } catch (err) {
        console.error("❌ Lỗi kết nối MySQL:", err.message);
        process.exit(1); // Dừng server nếu kết nối thất bại
    }
})();

// Middleware kiểm tra dữ liệu đầu vào
const validateStudent = (req, res, next) => {
    const { student_id, full_name, date_of_birth, gender, class_name, major, email, status } = req.body;

    if (!student_id || student_id.length > 10) {
        return res.status(400).json({ error: 'Mã số sinh viên không hợp lệ (tối đa 10 ký tự)' });
    }
    if (!full_name || full_name.length < 2) {
        return res.status(400).json({ error: 'Họ tên không hợp lệ (tối thiểu 2 ký tự)' });
    }
    if (!email || !/^[\w.-]+@[a-zA-Z\d.-]+\.[a-zA-Z]{2,}$/.test(email)) {
        return res.status(400).json({ error: 'Email không hợp lệ' });
    }
    if (!['Male', 'Female', 'Other'].includes(gender)) {
        return res.status(400).json({ error: 'Giới tính phải là Male, Female hoặc Other' });
    }
    if (!['Studying', 'Graduated'].includes(status)) {
        return res.status(400).json({ error: 'Trạng thái phải là Studying hoặc Graduated' });
    }
    if (!date_of_birth || !/^\d{4}-\d{2}-\d{2}$/.test(date_of_birth)) {
        return res.status(400).json({ error: 'Ngày sinh phải có định dạng YYYY-MM-DD' });
    }
    if (!class_name || class_name.length > 20) {
        return res.status(400).json({ error: 'Tên lớp không hợp lệ (tối đa 20 ký tự)' });
    }
    if (!major || major.length > 50) {
        return res.status(400).json({ error: 'Chuyên ngành không hợp lệ (tối đa 50 ký tự)' });
    }

    next();
};

// API thêm sinh viên
app.post('/students', validateStudent, async (req, res) => {
    const { student_id, full_name, date_of_birth, gender, class_name, major, email, status } = req.body;

    try {
        const [result] = await db.query(
            `INSERT INTO Students (student_id, full_name, date_of_birth, gender, class_name, major, email, status)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [student_id, full_name, date_of_birth, gender, class_name, major, email, status]
        );
        res.status(201).json({ message: '✅ Thêm sinh viên thành công', student_id });
    } catch (error) {
        console.error("❌ Lỗi thêm sinh viên:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API lấy danh sách sinh viên
app.get('/students', async (req, res) => {
    try {
        const [rows] = await db.query('SELECT * FROM Students ORDER BY full_name ASC');
        res.json(rows);
    } catch (error) {
        console.error("❌ Lỗi lấy danh sách sinh viên:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API chi tiết sinh viên
app.get('/students/:student_id', async (req, res) => {
    try {
        const [rows] = await db.query('SELECT * FROM Students WHERE student_id = ?', [req.params.student_id]);
        if (rows.length === 0) {
            return res.status(404).json({ error: 'Không tìm thấy sinh viên' });
        }
        res.json(rows[0]);
    } catch (error) {
        console.error("❌ Lỗi lấy chi tiết sinh viên:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API cập nhật sinh viên
app.put('/students/:student_id', validateStudent, async (req, res) => {
    const { full_name, date_of_birth, gender, class_name, major, email, status } = req.body;

    try {
        const [result] = await db.query(
            `UPDATE Students
             SET full_name = ?, date_of_birth = ?, gender = ?, class_name = ?, major = ?, email = ?, status = ?
             WHERE student_id = ?`,
            [full_name, date_of_birth, gender, class_name, major, email, status, req.params.student_id]
        );
        if (result.affectedRows === 0) {
            return res.status(404).json({ error: 'Không tìm thấy sinh viên' });
        }
        res.json({ message: '✅ Cập nhật sinh viên thành công' });
    } catch (error) {
        console.error("❌ Lỗi cập nhật sinh viên:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API xóa sinh viên
app.delete('/students/:student_id', async (req, res) => {
    try {
        const [result] = await db.query('DELETE FROM Students WHERE student_id = ?', [req.params.student_id]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ error: 'Không tìm thấy sinh viên để xóa' });
        }
        res.json({ message: '✅ Xóa sinh viên thành công' });
    } catch (error) {
        console.error("❌ Lỗi xóa sinh viên:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API tìm kiếm sinh viên
app.get('/students/search', async (req, res) => {
    const { keyword = '', class_name = '', status = '' } = req.query;
    const searchQuery = `%${keyword}%`;

    try {
        const [rows] = await db.query(
            `SELECT * FROM Students
             WHERE (full_name LIKE ? OR student_id LIKE ?)
             AND (? = '' OR class_name = ?)
             AND (? = '' OR status = ?)
             ORDER BY full_name ASC`,
            [searchQuery, searchQuery, class_name, class_name, status, status]
        );
        res.json(rows);
    } catch (error) {
        console.error("❌ Lỗi tìm kiếm sinh viên:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API báo cáo thống kê
app.get('/students/report', async (req, res) => {
    try {
        const [total] = await db.query('SELECT COUNT(*) as total FROM Students');
        const [byClass] = await db.query('SELECT class_name, COUNT(*) as count FROM Students GROUP BY class_name');
        const [byStatus] = await db.query('SELECT status, COUNT(*) as count FROM Students GROUP BY status');

        res.json({
            total: total[0].total,
            byClass,
            byStatus,
        });
    } catch (error) {
        console.error("❌ Lỗi báo cáo thống kê:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// API đăng nhập (thêm để hoàn thiện)
app.post('/login', async (req, res) => {
    const { email, password } = req.body;
    try {
        const [rows] = await db.query(
            'SELECT * FROM Users WHERE email = ? AND password = ?',
            [email, password]
        );
        if (rows.length > 0) {
            res.json({ success: true, message: 'Đăng nhập thành công' });
        } else {
            res.json({ success: false, message: 'Email hoặc mật khẩu không đúng' });
        }
    } catch (error) {
        console.error("❌ Lỗi đăng nhập:", error);
        res.status(500).json({ error: `Lỗi server: ${error.message}` });
    }
});

// Khởi chạy server
app.listen(PORT, () => {
    console.log(`🚀 Server đang chạy tại http://localhost:${PORT}`);
});