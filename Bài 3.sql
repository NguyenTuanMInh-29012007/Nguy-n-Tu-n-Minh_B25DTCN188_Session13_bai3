use rikkeiclinicdb;

CREATE TABLE Price_Changes_Log(
	Log_id INT PRIMARY KEY auto_increment,
	medicine_id INT,
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    status_message VARCHAR(255),
    difference_In_Amount DECIMAL(18,2), -- tiền chênh lệch
	Time_change DATETIME DEFAULT current_timestamp
);

DROP TRIGGER IF EXISTS medicinePriceUpdate;

DELIMITER //
CREATE TRIGGER medicinePriceUpdate
BEFORE UPDATE ON medicines
FOR EACH ROW
BEGIN
	DECLARE v_status_message VARCHAR(255);
    DECLARE v_difference_In_Amount DECIMAL(18,2);
    
    IF NEW.price < 0 THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc không hợp lệ!';
	ELSEIF NEW.price <> OLD.price THEN
		SET v_difference_In_Amount = ABS(NEW.price - OLD.price);
        IF NEW.price > OLD.price THEN
			SET v_status_message = 'Tăng giá';
		ELSE
			SET v_status_message = 'Giảm giá';
		END IF;
        
        INSERT INTO Price_Changes_Log(medicine_id, old_price, new_price , status_message, difference_In_Amount)
        VALUES (OLD.medicine_id , OLD.price, NEW.price, v_status_message, v_difference_In_Amount);
	END IF;
END //
DELIMITER ;

-- từ bảng check giá trị ban đầu
SELECT * FROM medicines;

-- giá trị kiểm thử
-- tăng giá
UPDATE Medicines SET price = 60000 WHERE medicine_id = 1;
-- giảm giá
UPDATE Medicines SET price = 2000 WHERE medicine_id = 2;
-- giá lỗi 
UPDATE Medicines SET price = -1000 WHERE medicine_id = 2;
-- Không sinh Log
UPDATE Medicines SET stock = 10 WHERE medicine_id = 2;

-- check bảng lưu trữ thông tin vừa thay đổi
SELECT * FROM Price_Changes_Log;

