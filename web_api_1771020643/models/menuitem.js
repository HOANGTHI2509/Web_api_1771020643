'use strict';
const { Model } = require('sequelize');
module.exports = (sequelize, DataTypes) => {
  class MenuItem extends Model {
    static associate(models) {
  MenuItem.hasMany(models.ReservationItem, { foreignKey: 'menu_item_id' });
}
  }
  MenuItem.init({
    name: DataTypes.STRING,
    description: DataTypes.TEXT,
    category: DataTypes.STRING,
    price: DataTypes.DECIMAL,
    image_url: DataTypes.STRING,
    preparation_time: DataTypes.INTEGER,
    is_vegetarian: DataTypes.BOOLEAN,
    is_spicy: DataTypes.BOOLEAN,
    is_available: DataTypes.BOOLEAN,
    rating: DataTypes.DECIMAL
  }, {
    sequelize,
    modelName: 'MenuItem',
  });
  return MenuItem;
};