create database ktra_cuoi_mon;
use ktra_cuoi_mon;
-- bảng 1
CREATE TABLE Customers (
  customer_id VARCHAR(10) PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  phone_number VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL,
  join_date DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE Insurance_Packages (
  package_id VARCHAR(10) PRIMARY KEY,
  package_name VARCHAR(100) NOT NULL,
  max_limit BIGINT NOT NULL CHECK (max_limit > 0),
  base_premium BIGINT NOT NULL CHECK (base_premium > 0),
  CHECK (package_name REGEXP 'Sức khỏe|Ô tô|Nhân thọ|Du lịch|Tai nạn')
);

CREATE TABLE Policies (
  policy_id VARCHAR(10) PRIMARY KEY,
  customer_id VARCHAR(10) NOT NULL,
  package_id VARCHAR(10) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status VARCHAR(10) NOT NULL CHECK (status IN ('Active','Expired','Cancelled')),
  CONSTRAINT fk_pol_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON UPDATE CASCADE ON DELETE NO ACTION,
  CONSTRAINT fk_pol_package FOREIGN KEY (package_id) REFERENCES Insurance_Packages(package_id) ON UPDATE CASCADE ON DELETE NO ACTION,
  CHECK (end_date > start_date)
);

CREATE TABLE Claims (
  claim_id VARCHAR(10) PRIMARY KEY,
  policy_id VARCHAR(10) NOT NULL,
  claim_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  claim_amount BIGINT NOT NULL CHECK (claim_amount > 0),
  status VARCHAR(10) NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Approved','Rejected')),
  CONSTRAINT fk_claim_policy FOREIGN KEY (policy_id) REFERENCES Policies(policy_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Claim_Processing_Log (
  log_id VARCHAR(10) PRIMARY KEY,
  claim_id VARCHAR(10) NOT NULL,
  action_detail TEXT NOT NULL,
  recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  processor VARCHAR(100) NOT NULL,
  CONSTRAINT fk_log_claim FOREIGN KEY (claim_id) REFERENCES Claims(claim_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

INSERT INTO Customers (customer_id, full_name, phone_number, email, join_date) VALUES
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

INSERT INTO Insurance_Packages (package_id, package_name, max_limit, base_premium) VALUES
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);

INSERT INTO Policies (policy_id, customer_id, package_id, start_date, end_date, status) VALUES
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

INSERT INTO Claims (claim_id, policy_id, claim_date, claim_amount, status) VALUES
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');

INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor) VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');
set sql_safe_updates = 0;

-- câu 1:
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;
-- câu 2:
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-20';
-- TRUY VẤN DỮ LIỆU CƠ BẢN
-- câu 1:
SELECT Policy_ID,Customer_ID,Package_ID,Start_Date,End_Date,Status
FROM Policies
WHERE Status = 'Active' AND End_Date > '2026-01-01' AND End_Date < '2026-12-31';
-- câu 2: 
SELECT email,full_name
FROM Customers
WHERE full_name LIKE '%Hoang%'
AND join_date > '2025-01-01';
-- câu 3:
SELECT claim_id,policy_id,claim_date,claim_amount,status
FROM Claims
ORDER BY  claim_amount asc
LIMIT 3 OFFSET 1;
-- TRUY VẤN DỮ LIỆU NÂNG CAO 
-- câu 1:
SELECT c.full_name AS customer_name,
       ip.package_name,
       p.start_date,
       cl.claim_amount
FROM Policies p
JOIN Customers c ON p.customer_id = c.customer_id
JOIN Insurance_Packages ip ON p.package_id = ip.package_id
LEFT JOIN Claims cl ON p.policy_id = cl.policy_id
ORDER BY c.full_name, p.start_date;

-- Câu 2:
SELECT c.customer_id, c.full_name, SUM(cl.claim_amount) AS total_paid
FROM Customers c
JOIN Policies p ON c.customer_id = p.customer_id
JOIN Claims cl ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id, c.full_name
HAVING SUM(cl.claim_amount) > 50000000;

-- Câu 3:
SELECT ip.package_id, ip.package_name, COUNT(DISTINCT p.customer_id) AS num_customers
FROM Insurance_Packages ip
JOIN Policies p ON ip.package_id = p.package_id
GROUP BY ip.package_id, ip.package_name
ORDER BY num_customers DESC
LIMIT 1;
-- phần 4: INDEX & VIEW
-- Câu 1: 
CREATE INDEX idx_policy_status_date ON Policies (status, start_date);

-- Câu 2: 
CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT c.customer_id,
       c.full_name,
       COUNT(p.policy_id) AS total_policies,
       IFNULL(SUM(ip.base_premium),0) AS total_base_premium
FROM Customers c
LEFT JOIN Policies p ON c.customer_id = p.customer_id
LEFT JOIN Insurance_Packages ip ON p.package_id = ip.package_id
GROUP BY c.customer_id, c.full_name;
-- phần 5: TRIGGER
-- câu 1:
DELIMITER //
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
  IF NEW.status = 'Approved' AND OLD.status <> 'Approved' THEN
    INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, processor)
    VALUES (CONCAT('L', RIGHT(CONVERT(UUID_SHORT(), CHAR),9)),
            NEW.claim_id,
            'Payment processed to customer',
            'system');
  END IF;
END;
//
-- câu 2:
CREATE TRIGGER trg_prevent_delete_active_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
  IF OLD.status = 'Active' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete policy with status Active';
  END IF;
END ;
//

DELIMITER ;







