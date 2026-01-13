'use strict';
const { Model } = require('sequelize');
module.exports = (sequelize, DataTypes) => {
  class Reservation extends Model {
    static associate(models) {
  // Một đơn đặt bàn thuộc về 1 khách
  Reservation.belongsTo(models.Customer, { foreignKey: 'customer_id' });
  // Một đơn đặt bàn có nhiều món (items)
  Reservation.hasMany(models.ReservationItem, { foreignKey: 'reservation_id' });
}
  }
  Reservation.init({
    customer_id: DataTypes.INTEGER,
    reservation_number: DataTypes.STRING,
    reservation_date: DataTypes.DATE,
    number_of_guests: DataTypes.INTEGER,
    table_number: DataTypes.STRING,
    status: DataTypes.STRING,
    special_requests: DataTypes.TEXT,
    subtotal: DataTypes.DECIMAL,
    service_charge: DataTypes.DECIMAL,
    discount: DataTypes.DECIMAL,
    total: DataTypes.DECIMAL,
    payment_method: DataTypes.STRING,
    payment_status: DataTypes.STRING
  }, {
    sequelize,
    modelName: 'Reservation',
  });
  return Reservation;
};