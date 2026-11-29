-- 01: Oracle tables for the sample. Run this first in Oracle Live SQL.

CREATE TABLE distribution_centers (
  id    NUMBER PRIMARY KEY,
  name  VARCHAR2(100)
);

CREATE TABLE products (
  id                      NUMBER PRIMARY KEY,
  category                VARCHAR2(100),
  department              VARCHAR2(20),
  cost                    NUMBER(10,2),
  distribution_center_id  NUMBER REFERENCES distribution_centers(id)
);

CREATE TABLE order_items (
  id          NUMBER PRIMARY KEY,
  product_id  NUMBER REFERENCES products(id),
  status      VARCHAR2(20),
  sale_price  NUMBER(10,2),
  created_at  TIMESTAMP
);
