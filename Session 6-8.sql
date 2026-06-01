CREATE DATABASE Order_Customer;
CREATE SCHEMA OC;
CREATE TABLE OC.Order (
                          id             SERIAL          PRIMARY KEY,
                          customer_id    INT,
                          order_date     DATE,
                          total_amount   NUMERIC(10,2)
);

CREATE TABLE OC.Customer(
                            customer_id SERIAL PRIMARY KEY,
                            name VARCHAR(100)
);

INSERT INTO OC.Order (id, customer_id, order_date, total_amount)
VALUES      (1,  1, '2024-01-05',  1500000.00),
            (2,  2, '2024-01-12',  3200000.00),
            (3,  1, '2024-02-08',   850000.00),
            (4,  3, '2024-02-20',  5000000.00),
            (5,  2, '2024-03-15',  2100000.00),
            (6,  4, '2024-03-28',   670000.00),
            (7,  3, '2024-04-10',  4300000.00);

INSERT INTO OC.Customer (customer_id, name)
VALUES
    (1, 'Nguyễn Văn An'),
    (2, 'Trần Thị Bình'),
    (3, 'Lê Quốc Cường'),
    (4, 'Phạm Thị Dung'),
    (5, 'Hoàng Văn Em');



---1. Hiển thị tên khách hàng và tổng tiền đã mua, sắp xếp theo tổng tiền giảm dần
SELECT c.name "Tên khách hàng",
        SUM(o.total_amount) "Tổng tiền đã mua"
FROM OC.Customer c
INNER JOIN oc.Order o on c.customer_id = o.customer_id
GROUP BY c.name
ORDER BY SUM(o.total_amount) DESC;

---2. Tìm khách hàng có tổng chi tiêu cao nhất (dùng Subquery với MAX)
SELECT
    c.customer_id,
    c.name                  AS "Tên khách hàng",
    SUM(o.total_amount)      AS "Tổng chi tiêu"
FROM OC.Customer c
         INNER JOIN OC.Order o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
HAVING SUM(o.total_amount) = (
    SELECT MAX(sub.tong_chi_tieu)        -- ✅ 1 cột, 1 giá trị
    FROM (
             SELECT SUM(o.total_amount) AS tong_chi_tieu
             FROM OC.Order
             GROUP BY customer_id             -- tính tổng từng KH
         ) AS sub
);

---3. Liệt kê khách hàng chưa từng mua hàng (LEFT JOIN + IS NULL)
SELECT
    c.customer_id,
    c.name
FROM OC.Customer c
         LEFT JOIN OC.Order o ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;


---4. Hiển thị khách hàng có tổng chi tiêu > trung bình của toàn bộ khách hàng (dùng Subquery trong HAVING)
SELECT
    c.customer_id,
    c.name                  AS "Tên khách hàng",
    SUM(o.total_amount)      AS "Tổng chi tiêu"
FROM OC.Customer c
         INNER JOIN OC.Order o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
HAVING SUM(o.total_amount) > (
    SELECT AVG(o2.total_amount)
    FROM OC.Order o2

);
