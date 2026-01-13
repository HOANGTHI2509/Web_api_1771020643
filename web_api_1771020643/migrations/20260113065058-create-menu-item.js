'use strict';
module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.createTable('MenuItems', {
      id: { allowNull: false, autoIncrement: true, primaryKey: true, type: Sequelize.INTEGER },
      name: { type: Sequelize.STRING, allowNull: false },
      description: { type: Sequelize.TEXT },
      category: { type: Sequelize.STRING, allowNull: false }, // Enum trong SQLite là String
      price: { type: Sequelize.DECIMAL(10, 2), allowNull: false },
      image_url: { type: Sequelize.STRING },
      preparation_time: { type: Sequelize.INTEGER },
      is_vegetarian: { type: Sequelize.BOOLEAN, defaultValue: false },
      is_spicy: { type: Sequelize.BOOLEAN, defaultValue: false },
      is_available: { type: Sequelize.BOOLEAN, defaultValue: true },
      // Yêu cầu đề bài:
      rating: { type: Sequelize.DECIMAL(3, 1), defaultValue: 0.0 },
      
      createdAt: { allowNull: false, type: Sequelize.DATE },
      updatedAt: { allowNull: false, type: Sequelize.DATE }
    });
  },
  async down(queryInterface, Sequelize) { await queryInterface.dropTable('MenuItems'); }
};