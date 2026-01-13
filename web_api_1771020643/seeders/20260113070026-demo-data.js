'use strict';
const bcrypt = require('bcryptjs');

/** @type {import('sequelize-cli').Migration} */
module.exports = {
  async up (queryInterface, Sequelize) {
    // Mật khẩu chung: 123456
    const password = await bcrypt.hash('123456', 10);
    
    // =============================================
    // 1. SEED CUSTOMERS (5 Người)
    // =============================================
    await queryInterface.bulkInsert('Customers', [
      {
        email: 'admin@test.com', password: password, full_name: 'Super Admin',
        phone_number: '0900000000', address: 'Hà Nội', loyalty_points: 1000,
        role: 'admin', is_active: true,
        createdAt: new Date(), updatedAt: new Date()
      },
      {
        email: 'sv1771020643@test.com', password: password, full_name: 'Nguyễn Văn Sinh Viên',
        phone_number: '0123456789', address: 'TP.HCM', loyalty_points: 50,
        role: 'customer', is_active: true,
        createdAt: new Date(), updatedAt: new Date()
      },
      {
        email: 'customer1@test.com', password: password, full_name: 'Trần Thị Khách',
        phone_number: '0911111111', address: 'Đà Nẵng', loyalty_points: 200,
        role: 'customer', is_active: true,
        createdAt: new Date(), updatedAt: new Date()
      },
      {
        email: 'customer2@test.com', password: password, full_name: 'Lê Văn B',
        phone_number: '0922222222', address: 'Cần Thơ', loyalty_points: 0,
        role: 'customer', is_active: true,
        createdAt: new Date(), updatedAt: new Date()
      },
      {
        email: 'customer3@test.com', password: password, full_name: 'Phạm Thị C',
        phone_number: '0933333333', address: 'Hải Phòng', loyalty_points: 10,
        role: 'customer', is_active: true,
        createdAt: new Date(), updatedAt: new Date()
      }
    ]);

    // =============================================
    // 2. SEED TABLES (8 Bàn)
    // =============================================
    await queryInterface.bulkInsert('Tables', [
      { table_number: 'T01', capacity: 2, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'T02', capacity: 2, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'T03', capacity: 4, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'T04', capacity: 4, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'T05', capacity: 6, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'T06', capacity: 6, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'VIP1', capacity: 10, is_available: true, createdAt: new Date(), updatedAt: new Date() },
      { table_number: 'VIP2', capacity: 12, is_available: true, createdAt: new Date(), updatedAt: new Date() }
    ]);

    // =============================================
    // 3. SEED MENU ITEMS (20 Món)
    // =============================================
    // Categories: "Appetizer", "Main Course", "Dessert", "Beverage", "Soup"
    const menuItems = [
      // Appetizer (Khai vị)
      { name: 'Gỏi Cuốn Tôm Thịt', description: 'Gỏi cuốn tươi ngon với tôm, thịt ba chỉ và rau sống', price: 65000, category: 'Appetizer', preparation_time: 10, rating: 4.8 },
      { name: 'Chả Giò Rế', description: 'Chả giò chiên giòn rụm nhân hải sản', price: 75000, category: 'Appetizer', preparation_time: 15, rating: 4.5 },
      { name: 'Salad Rong Nho', description: 'Salad rong nho sốt mè rang tốt cho sức khỏe', price: 85000, category: 'Appetizer', preparation_time: 10, is_vegetarian: true, rating: 4.6 },
      { name: 'Khoai Tây Chiên', description: 'Khoai tây chiên bơ tỏi thơm lừng', price: 50000, category: 'Appetizer', preparation_time: 15, is_vegetarian: true, rating: 4.2 },
      
      // Soup (Súp/Canh)
      { name: 'Súp Cua Bắp Mỹ', description: 'Súp cua nóng hổi với bắp ngọt và trứng cút', price: 45000, category: 'Soup', preparation_time: 10, rating: 4.7 },
      { name: 'Súp Bí Đỏ Kem Tươi', description: 'Súp bí đỏ béo ngậy kèm bánh mì nướng', price: 55000, category: 'Soup', preparation_time: 15, is_vegetarian: true, rating: 4.3 },
      { name: 'Canh Chua Cá Lóc', description: 'Canh chua đậm đà hương vị miền Tây', price: 120000, category: 'Soup', preparation_time: 20, is_spicy: true, rating: 4.9 },

      // Main Course (Món chính)
      { name: 'Phở Bò Đặc Biệt', description: 'Phở bò tái nạm gầu, nước dùng hầm 24h', price: 95000, category: 'Main Course', preparation_time: 15, rating: 5.0 },
      { name: 'Bò Lúc Lắc Khoai Tây', description: 'Thịt bò Mỹ lúc lắc mềm ngọt kèm khoai tây chiên', price: 180000, category: 'Main Course', preparation_time: 20, rating: 4.8 },
      { name: 'Cơm Chiên Dương Châu', description: 'Cơm chiên hạt vàng ươm với lạp xưởng, tôm, đậu', price: 110000, category: 'Main Course', preparation_time: 15, rating: 4.4 },
      { name: 'Mì Ý Sốt Bò Bằm', description: 'Spaghetti sốt Bolognese truyền thống', price: 135000, category: 'Main Course', preparation_time: 20, rating: 4.6 },
      { name: 'Cà Ri Gà', description: 'Cà ri gà nước cốt dừa béo ngậy ăn kèm bánh mì', price: 105000, category: 'Main Course', preparation_time: 25, is_spicy: true, rating: 4.7 },
      { name: 'Sườn Nướng BBQ', description: 'Sườn heo nướng sốt BBQ đậm đà', price: 210000, category: 'Main Course', preparation_time: 30, rating: 4.9 },
      { name: 'Đậu Hũ Tứ Xuyên', description: 'Đậu hũ non sốt cay nồng chuẩn vị Trung Hoa', price: 90000, category: 'Main Course', preparation_time: 15, is_vegetarian: true, is_spicy: true, rating: 4.5 },

      // Dessert (Tráng miệng)
      { name: 'Bánh Flan Caramel', description: 'Bánh flan mềm mịn thơm mùi trứng sữa', price: 35000, category: 'Dessert', preparation_time: 5, rating: 4.8 },
      { name: 'Chè Khúc Bạch', description: 'Chè khúc bạch thanh mát với hạnh nhân và vải', price: 45000, category: 'Dessert', preparation_time: 5, rating: 4.6 },
      { name: 'Kem Trái Cây', description: 'Kem dừa, dâu, socola tùy chọn', price: 40000, category: 'Dessert', preparation_time: 5, rating: 4.3 },

      // Beverage (Đồ uống)
      { name: 'Trà Sữa Trân Châu', description: 'Trà sữa đậm vị trà kèm trân châu đen', price: 55000, category: 'Beverage', preparation_time: 5, rating: 4.9 },
      { name: 'Nước Ép Cam', description: 'Nước cam tươi nguyên chất không đường', price: 45000, category: 'Beverage', preparation_time: 5, rating: 4.7 },
      { name: 'Sinh Tố Bơ', description: 'Sinh tố bơ sáp béo ngậy ít sữa', price: 60000, category: 'Beverage', preparation_time: 10, rating: 4.8 },
    ];

    // Thêm trường timestamps và insert
    const itemsWithTime = menuItems.map(item => ({
      ...item,
      image_url: 'https://placehold.co/600x400?text=' + encodeURIComponent(item.name),
      is_available: true,
      is_vegetarian: item.is_vegetarian || false,
      is_spicy: item.is_spicy || false,
      createdAt: new Date(),
      updatedAt: new Date()
    }));
    await queryInterface.bulkInsert('MenuItems', itemsWithTime);

    // =============================================
    // 4. SEED RESERVATIONS (10 Đơn)
    // =============================================
    // Giả định ID khách hàng: 2, 3, 4, 5 (Khách thường)
    const reservations = [];
    const statuses = ['pending', 'confirmed', 'seated', 'completed', 'cancelled'];
    
    for (let i = 1; i <= 10; i++) {
      const status = statuses[i % statuses.length]; // Xoay vòng trạng thái
      reservations.push({
        customer_id: (i % 4) + 2, // ID user 2, 3, 4, 5
        reservation_number: `RES-2024-${1000 + i}`,
        reservation_date: new Date(),
        number_of_guests: (i % 4) + 2, // 2-5 khách
        table_number: status === 'confirmed' || status === 'seated' ? `T0${i}` : null,
        status: status,
        special_requests: i % 2 === 0 ? 'Gần cửa sổ' : null,
        subtotal: 500000,
        service_charge: 50000,
        total: 550000,
        payment_status: status === 'completed' ? 'paid' : 'pending',
        createdAt: new Date(),
        updatedAt: new Date()
      });
    }
    await queryInterface.bulkInsert('Reservations', reservations);

    // =============================================
    // 5. SEED RESERVATION ITEMS (Món trong đơn)
    // =============================================
    const resItems = [];
    // Mỗi đơn hàng có 2 món
    for (let i = 1; i <= 10; i++) {
      // Món 1
      resItems.push({
        reservation_id: i, // ID đơn hàng 1-10
        menu_item_id: (i % 20) + 1, // ID món 1-20
        quantity: 2,
        price: 100000,
        createdAt: new Date(),
        updatedAt: new Date()
      });
      // Món 2
      resItems.push({
        reservation_id: i,
        menu_item_id: ((i + 1) % 20) + 1,
        quantity: 1,
        price: 50000,
        createdAt: new Date(),
        updatedAt: new Date()
      });
    }
    await queryInterface.bulkInsert('ReservationItems', resItems);
  },

  async down (queryInterface, Sequelize) {
    await queryInterface.bulkDelete('ReservationItems', null, {});
    await queryInterface.bulkDelete('Reservations', null, {});
    await queryInterface.bulkDelete('MenuItems', null, {});
    await queryInterface.bulkDelete('Tables', null, {});
    await queryInterface.bulkDelete('Customers', null, {});
  }
};