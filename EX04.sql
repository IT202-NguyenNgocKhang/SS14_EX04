USE rikkeiclinicdb;

DELIMITER //
	CREATE PROCEDURE PayHospitalFee( IN p_patient_id INT, IN p_amount DECIMAL(18,2), OUT p_message VARCHAR(100) )
	BEGIN
		DECLARE localBalance DECIMAL(18,2);

		START TRANSACTION;
		-- LẤY SỐ DƯ VÍ HIỆN TẠI
		SELECT balance INTO localBalance
		FROM Wallets
		WHERE patient_id = p_patient_id;

		-- KIỂM TRA SỐ TIỀN ÂM
		IF p_amount < 0 THEN
			SET p_message = 'Lỗi: Số tiền thanh toán không hợp lệ';
			ROLLBACK;
		-- KIỂM TRA SỐ DƯ KHÔNG ĐỦ
		ELSEIF localBalance < p_amount THEN
			SET p_message = 'Lỗi: Số dư ví không đủ';
			ROLLBACK;
		ELSE
			-- TRỪ TIỀN TRONG VÍ
			UPDATE Wallets
			SET balance = balance - p_amount
			WHERE patient_id = p_patient_id;

			-- GIẢM CÔNG NỢ
			UPDATE Patient_Invoices
			SET total_due = COALESCE(total_due,0) - p_amount
			WHERE patient_id = p_patient_id;

			COMMIT;
			SET p_message = 'Đã thanh toán thành công';
		END IF;
	END //
DELIMITER ;

-- GIAO DỊCH HỢP LỆ
SET @msg = '';
CALL PayHospitalFee(1, 500000, @msg);
SELECT @msg;

-- SỐ DƯ VÍ KHÔNG ĐỦ
SET @msg = '';
CALL PayHospitalFee(1, 99999999, @msg);
SELECT @msg;

-- SỐ TIỀN ÂM
SET @msg = '';
CALL PayHospitalFee(1, -50000, @msg);
SELECT @msg;
