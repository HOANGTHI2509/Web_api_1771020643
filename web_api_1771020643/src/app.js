const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
// Import Models và Sequelize
const { sequelize, Customer, MenuItem, Reservation, ReservationItem, Table, Sequelize } = require('../models');
const { Op } = Sequelize; // Dùng để tìm kiếm (Like, Or...)
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// --- CẤU HÌNH ---
const STUDENT_ID = "1771020643"; // Mã sinh viên
const SECRET_KEY = "SECRET_KEY_THI_WEB_API";

// ==========================================
// 1. MIDDLEWARE (BẢO MẬT)
// ==========================================

// 1.1 Xác thực đăng nhập
const authenticateToken = (req, res, next) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) return res.status(401).json({ message: "Chưa đăng nhập (Thiếu Token)" });

    jwt.verify(token, SECRET_KEY, (err, user) => {
        if (err) return res.status(403).json({ message: "Token không hợp lệ hoặc hết hạn" });
        req.user = user;
        next();
    });
};

// 1.2 Xác thực quyền Admin
const authorizeAdmin = (req, res, next) => {
    if (req.user && req.user.role === 'admin') {
        next();
    } else {
        res.status(403).json({ message: "Từ chối truy cập! Chỉ dành cho Admin." });
    }
};

// ==========================================
// 2. AUTHENTICATION
// ==========================================

app.post('/api/auth/register', async (req, res) => {
    try {
        const { email, password, full_name, phone_number, address } = req.body;
        const exists = await Customer.findOne({ where: { email } });
        if (exists) return res.status(400).json({ message: "Email đã tồn tại" });

        const hash = bcrypt.hashSync(password, 10);
        await Customer.create({
            email, password: hash, full_name, phone_number, address,
            loyalty_points: 0,
            role: 'customer'
        });
        res.status(201).json({ message: "Đăng ký thành công" });
    } catch (e) { res.status(500).json({ error: e.message }); }
});

app.post('/api/auth/login', async (req, res) => {
    try {
        const { email, password } = req.body;
        const user = await Customer.findOne({ where: { email } });

        if (!user || !bcrypt.compareSync(password, user.password)) {
            return res.status(401).json({ message: "Sai email hoặc mật khẩu" });
        }

        const token = jwt.sign({ 
            id: user.id, 
            email: user.email, 
            role: user.role || 'customer' 
        }, SECRET_KEY, { expiresIn: '1d' });

        return res.json({
            message: "Đăng nhập thành công",
            token: token,
            user: {
                id: user.id, email: user.email, full_name: user.full_name,
                role: user.role, loyalty_points: user.loyalty_points
            },
            student_id: STUDENT_ID
        });
    } catch (error) { res.status(500).json({ error: error.message }); }
});

app.get('/api/auth/me', authenticateToken, async (req, res) => {
    try {
        const user = await Customer.findByPk(req.user.id, { attributes: { exclude: ['password'] } });
        res.json(user);
    } catch (e) { res.status(500).json(e); }
});

// ==========================================
// 3. CUSTOMER MANAGEMENT
// ==========================================

app.get('/api/customers', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        const customers = await Customer.findAll({ attributes: { exclude: ['password'] } });
        res.json(customers);
    } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/customers/:id', authenticateToken, async (req, res) => {
    try {
        const reqId = parseInt(req.params.id);
        if (req.user.role !== 'admin' && req.user.id !== reqId) {
            return res.status(403).json({ message: "Không có quyền" });
        }
        const customer = await Customer.findByPk(reqId, { attributes: { exclude: ['password'] } });
        if (!customer) return res.status(404).json({ message: "Not found" });
        res.json(customer);
    } catch (e) { res.status(500).json(e); }
});

app.put('/api/customers/:id', authenticateToken, async (req, res) => {
    try {
        const reqId = parseInt(req.params.id);
        if (req.user.role !== 'admin' && req.user.id !== reqId) {
            return res.status(403).json({ message: "Không có quyền" });
        }
        await Customer.update(req.body, { where: { id: reqId } });
        res.json({ message: "Cập nhật thành công" });
    } catch (e) { res.status(500).json(e); }
});

// ==========================================
// 4. MENU MANAGEMENT (FULL)
// ==========================================

// 4.1 Get All (Search, Filter, Pagination)
app.get('/api/menu-items', async (req, res) => {
    try {
        const { page, limit, search, category, vegetarian_only, spicy_only, available_only } = req.query;
        const pageNum = parseInt(page) || 1;
        const pageSize = parseInt(limit) || 100;
        const offset = (pageNum - 1) * pageSize;

        const whereClause = {};
        if (search) {
            whereClause[Op.or] = [
                { name: { [Op.like]: `%${search}%` } },
                { description: { [Op.like]: `%${search}%` } }
            ];
        }
        if (category) whereClause.category = category;
        if (vegetarian_only === 'true') whereClause.is_vegetarian = true;
        if (spicy_only === 'true') whereClause.is_spicy = true;
        if (available_only === 'true') whereClause.is_available = true;

        const { count, rows } = await MenuItem.findAndCountAll({
            where: whereClause,
            limit: pageSize,
            offset: offset,
            order: [['createdAt', 'DESC']]
        });

        res.json({
            total_items: count,
            total_pages: Math.ceil(count / pageSize),
            current_page: pageNum,
            data: rows
        });
    } catch (e) { res.status(500).json({ error: e.message }); }
});

// 4.2 Get One
app.get('/api/menu-items/:id', async (req, res) => {
    const item = await MenuItem.findByPk(req.params.id);
    if (!item) return res.status(404).json({ message: "Not found" });
    res.json(item);
});

// 4.3 Add (Admin Only)
app.post('/api/menu-items', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        const item = await MenuItem.create(req.body);
        res.status(201).json(item);
    } catch (e) { res.status(500).json({ error: e.message }); }
});

// 4.4 Update (Admin Only)
app.put('/api/menu-items/:id', authenticateToken, authorizeAdmin, async (req, res) => {
    await MenuItem.update(req.body, { where: { id: req.params.id } });
    res.json({ message: "Updated successfully" });
});

// 4.5 Delete (Admin Only - Safe Logic)
app.delete('/api/menu-items/:id', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        const menuItemId = req.params.id;
        // Kiểm tra món có đang được dùng trong đơn chưa hoàn thành không
        const isUsed = await ReservationItem.findOne({
            where: { menu_item_id: menuItemId },
            include: [{
                model: Reservation,
                where: { status: { [Op.in]: ['pending', 'confirmed', 'seated'] } }
            }]
        });

        if (isUsed) return res.status(400).json({ message: "Không thể xóa món đang được đặt!" });

        await MenuItem.destroy({ where: { id: menuItemId } });
        res.json({ message: "Deleted successfully" });
    } catch (e) { res.status(500).json({ error: e.message }); }
});

// ==========================================
// 5. RESERVATION MANAGEMENT (FULL)
// ==========================================

// 5.1 Tạo đơn
app.post('/api/reservations', authenticateToken, async (req, res) => {
    try {
        const { reservation_date, number_of_guests, special_requests } = req.body;
        const newRes = await Reservation.create({
            customer_id: req.user.id,
            reservation_number: 'RES-' + Date.now(),
            reservation_date: reservation_date || new Date(),
            number_of_guests, special_requests,
            status: 'pending', subtotal: 0, total: 0
        });
        res.status(201).json(newRes);
    } catch (e) { res.status(500).json(e); }
});

// 5.2 Thêm món
app.post('/api/reservations/:id/items', authenticateToken, async (req, res) => {
    try {
        const { menu_item_id, quantity } = req.body;
        const reservation = await Reservation.findByPk(req.params.id);
        const item = await MenuItem.findByPk(menu_item_id);

        if (!reservation || !item) return res.status(404).json({ message: "Lỗi dữ liệu" });

        await ReservationItem.create({
            reservation_id: reservation.id,
            menu_item_id, quantity, price: item.price
        });

        const allItems = await ReservationItem.findAll({ where: { reservation_id: reservation.id } });
        let subtotal = 0;
        allItems.forEach(i => subtotal += (parseFloat(i.price) * i.quantity));
        const service_charge = subtotal * 0.1;
        const total = subtotal + service_charge;

        await reservation.update({ subtotal, service_charge, total });
        res.json({ message: "Thêm món thành công", total });
    } catch (e) { res.status(500).json(e); }
});

// 5.3 Xác nhận đặt bàn (Admin)
app.put('/api/reservations/:id/confirm', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        const { table_number } = req.body;
        const reservation = await Reservation.findByPk(req.params.id);
        const table = await Table.findOne({ where: { table_number } });

        if (!table || !table.is_available) return res.status(400).json({ message: "Bàn không trống" });

        await reservation.update({ status: 'confirmed', table_number });
        await table.update({ is_available: false });

        res.json({ message: "Đã xác nhận bàn" });
    } catch (e) { res.status(500).json(e); }
});

// 5.4 Lấy chi tiết đơn (Kèm items)
app.get('/api/reservations/:id', authenticateToken, async (req, res) => {
    try {
        const reservation = await Reservation.findByPk(req.params.id, {
            include: [{ model: ReservationItem, include: [MenuItem] }]
        });
        if (!reservation) return res.status(404).json({ message: "Not found" });
        if (req.user.role !== 'admin' && reservation.customer_id !== req.user.id) {
            return res.status(403).json({ message: "Không có quyền xem" });
        }
        res.json(reservation);
    } catch (e) { res.status(500).json(e); }
});

// 5.5 Lịch sử đơn hàng (Kèm items, Filter)
app.get('/api/customers/:id/reservations', authenticateToken, async (req, res) => {
    try {
        const reqId = parseInt(req.params.id);
        if (req.user.role !== 'admin' && req.user.id !== reqId) return res.status(403).json({ message: "Cấm" });

        const { page, limit, status } = req.query;
        const pageNum = parseInt(page) || 1;
        const pageSize = parseInt(limit) || 10;
        const offset = (pageNum - 1) * pageSize;
        const whereClause = { customer_id: reqId };
        if (status) whereClause.status = status;

        const { count, rows } = await Reservation.findAndCountAll({
            where: whereClause, limit: pageSize, offset: offset,
            order: [['createdAt', 'DESC']],
            include: [{ model: ReservationItem, include: [MenuItem] }]
        });
        res.json({ total_items: count, total_pages: Math.ceil(count / pageSize), current_page: pageNum, data: rows });
    } catch (e) { res.status(500).json(e); }
});

// 5.6 Thanh toán (Transaction)
app.post('/api/reservations/:id/pay', authenticateToken, async (req, res) => {
    const t = await sequelize.transaction();
    try {
        const { payment_method, use_loyalty_points, loyalty_points_to_use } = req.body;
        const reservation = await Reservation.findByPk(req.params.id);
        const customer = await Customer.findByPk(reservation.customer_id);

        let discount = 0;
        let pointsUsed = 0;
        if (use_loyalty_points && loyalty_points_to_use > 0) {
            if (customer.loyalty_points < loyalty_points_to_use) throw new Error("Thiếu điểm");
            discount = Math.min(loyalty_points_to_use * 1000, reservation.total * 0.5);
            pointsUsed = discount / 1000;
        }

        const finalTotal = reservation.total - discount;
        const pointsEarned = Math.floor(finalTotal * 0.01);

        await reservation.update({
            discount, total: finalTotal, payment_method,
            payment_status: 'paid', status: 'completed'
        }, { transaction: t });

        await customer.update({
            loyalty_points: customer.loyalty_points - pointsUsed + pointsEarned
        }, { transaction: t });

        if (reservation.table_number) {
            await Table.update({ is_available: true }, { where: { table_number: reservation.table_number }, transaction: t });
        }
        await t.commit();
        res.json({ success: true, final_total: finalTotal });
    } catch (e) { await t.rollback(); res.status(500).json({ error: e.message }); }
});

// 5.7 Hủy đơn
app.delete('/api/reservations/:id', authenticateToken, async (req, res) => {
    try {
        const reservation = await Reservation.findByPk(req.params.id);
        if (!reservation) return res.status(404).json({ message: "Not found" });

        const isAdmin = req.user.role === 'admin';
        const isOwner = req.user.id === reservation.customer_id;
        if (!isAdmin && !isOwner) return res.status(403).json({ message: "Cấm" });

        if (isOwner && !isAdmin && !['pending', 'confirmed'].includes(reservation.status)) {
            return res.status(400).json({ message: "Không thể hủy đơn này" });
        }

        await reservation.update({ status: 'cancelled' });
        if (reservation.table_number) {
            await Table.update({ is_available: true }, { where: { table_number: reservation.table_number } });
        }
        res.json({ message: "Đã hủy đơn" });
    } catch (e) { res.status(500).json(e); }
});

// ==========================================
// 6. TABLE MANAGEMENT (FULL)
// ==========================================

// 6.1 Lấy danh sách bàn
app.get('/api/tables', async (req, res) => {
    try {
        const whereClause = {};
        if (req.query.available_only === 'true') whereClause.is_available = true;
        const tables = await Table.findAll({ where: whereClause });
        res.json(tables);
    } catch (e) { res.status(500).json(e); }
});

// 6.2 Thêm bàn (Admin)
app.post('/api/tables', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        const table = await Table.create(req.body);
        res.status(201).json(table);
    } catch (e) { res.status(500).json(e); }
});

// 6.3 Sửa bàn (Admin)
app.put('/api/tables/:id', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        await Table.update(req.body, { where: { id: req.params.id } });
        res.json({ message: "Cập nhật bàn thành công" });
    } catch (e) { res.status(500).json(e); }
});

// 6.4 Xóa bàn (Admin)
app.delete('/api/tables/:id', authenticateToken, authorizeAdmin, async (req, res) => {
    try {
        await Table.destroy({ where: { id: req.params.id } });
        res.json({ message: "Xóa bàn thành công" });
    } catch (e) { res.status(500).json(e); }
});

// SERVER
const PORT = 3000;
app.listen(PORT, () => {
    console.log(`Server running at http://localhost:${PORT}`);
    console.log(`Student ID: ${STUDENT_ID}`);
});