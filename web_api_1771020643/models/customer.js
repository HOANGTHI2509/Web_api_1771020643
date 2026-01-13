'use strict';
const { Model } = require('sequelize');

module.exports = (sequelize, DataTypes) => {
  class Customer extends Model {
    static associate(models) {
      Customer.hasMany(models.Reservation, { foreignKey: 'customer_id' });
    }
  }
  Customer.init({
    email: {
      type: DataTypes.STRING,
      allowNull: false,
      unique: true
    },
    password: {
      type: DataTypes.STRING,
      allowNull: false
    },
    full_name: DataTypes.STRING,
    phone_number: DataTypes.STRING,
    address: DataTypes.STRING,
    loyalty_points: {
      type: DataTypes.INTEGER,
      defaultValue: 0
    },
    // --- THÊM TRƯỜNG ROLE ---
    role: {
      type: DataTypes.STRING,
      defaultValue: 'customer' // Mặc định ai đăng ký cũng là khách
    }
    // ------------------------
  }, {
    sequelize,
    modelName: 'Customer',
  });
  return Customer;
};