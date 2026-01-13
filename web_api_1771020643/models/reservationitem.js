'use strict';
const { Model } = require('sequelize');
module.exports = (sequelize, DataTypes) => {
  class ReservationItem extends Model {
    static associate(models) {
  // Item thuộc về đơn đặt bàn
  ReservationItem.belongsTo(models.Reservation, { foreignKey: 'reservation_id' });
  // Item liên kết với 1 món ăn trong menu (để lấy tên món, ảnh...)
  ReservationItem.belongsTo(models.MenuItem, { foreignKey: 'menu_item_id' });
}
  }
  ReservationItem.init({
    reservation_id: DataTypes.INTEGER,
    menu_item_id: DataTypes.INTEGER,
    quantity: DataTypes.INTEGER,
    price: DataTypes.DECIMAL
  }, {
    sequelize,
    modelName: 'ReservationItem',
  });
  return ReservationItem;
};