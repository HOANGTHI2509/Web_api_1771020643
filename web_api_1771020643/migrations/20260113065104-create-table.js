'use strict';
module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.createTable('Tables', {
      id: { allowNull: false, autoIncrement: true, primaryKey: true, type: Sequelize.INTEGER },
      table_number: { type: Sequelize.STRING, allowNull: false, unique: true },
      capacity: { type: Sequelize.INTEGER, allowNull: false },
      is_available: { type: Sequelize.BOOLEAN, defaultValue: true },
      
      createdAt: { allowNull: false, type: Sequelize.DATE },
      updatedAt: { allowNull: false, type: Sequelize.DATE }
    });
  },
  async down(queryInterface, Sequelize) { await queryInterface.dropTable('Tables'); }
};