'use strict';
module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.createTable('Customers', {
      id: { allowNull: false, autoIncrement: true, primaryKey: true, type: Sequelize.INTEGER },
      email: { type: Sequelize.STRING, allowNull: false, unique: true },
      password: { type: Sequelize.STRING, allowNull: false },
      full_name: { type: Sequelize.STRING, allowNull: false },
      phone_number: { type: Sequelize.STRING },
      address: { type: Sequelize.STRING },
      loyalty_points: { type: Sequelize.INTEGER, defaultValue: 0 },
      // Yêu cầu đề bài:
      is_active: { type: Sequelize.BOOLEAN, defaultValue: true },
      // Yêu cầu chức năng nâng cao (Gói 1):
      role: { type: Sequelize.STRING, defaultValue: 'customer' },
      
      createdAt: { allowNull: false, type: Sequelize.DATE },
      updatedAt: { allowNull: false, type: Sequelize.DATE }
    });
  },
  async down(queryInterface, Sequelize) { await queryInterface.dropTable('Customers'); }
};