-- Extracted from the uploaded Gym_Management_dbms.pdf (Phase 4).
-- Run Phase 3 schema and sample data first.

USE GymManagement;

USE GymManagement;
  DELIMITER //

  CREATE PROCEDURE sp_process_workout_sessions()
  BEGIN
      DECLARE v_done INT DEFAULT 0;
      DECLARE v_session_id INT;
      DECLARE v_member_name VARCHAR(100);
      DECLARE v_trainer_name VARCHAR(100);
      DECLARE v_session_date DATE;
      DECLARE v_start_time TIME;
      DECLARE v_session_type VARCHAR(40);

      DECLARE session_cursor CURSOR FOR
          SELECT S.Session_ID,
                 CONCAT(M.First_Name, ' ', M.Last_Name),
                 T.Trainer_Name,
                 S.Session_Date, S.Start_Time, S.Session_Type
          FROM Workout_Session S
          JOIN Member M ON M.Member_ID = S.Member_ID
          JOIN Trainer T ON T.Trainer_ID = S.Trainer_ID
          WHERE S.Session_Status = 'Scheduled'
          ORDER BY S.Session_Date, S.Start_Time;

      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

      OPEN session_cursor;
      session_loop: LOOP
          FETCH session_cursor INTO v_session_id, v_member_name,
              v_trainer_name, v_session_date, v_start_time, v_session_type;

           IF v_done = 1 THEN
               LEAVE session_loop;
           END IF;

          SELECT v_session_id AS Session_ID,
                 v_member_name AS Member_Name,
                 v_trainer_name AS Trainer_Name,
                 v_session_date AS Session_Date,
                 v_start_time AS Start_Time,
                 v_session_type AS Session_Type;
      END LOOP;
      CLOSE session_cursor;
  END //

  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE PROCEDURE sp_process_invoice_balances()
  BEGIN
      DECLARE v_done INT DEFAULT 0;
      DECLARE v_invoice_id INT;
      DECLARE v_net_amount DECIMAL(10,2);
      DECLARE v_paid_amount DECIMAL(10,2);
      DECLARE v_balance DECIMAL(10,2);

      DECLARE invoice_cursor CURSOR FOR
          SELECT Invoice_ID, Net_Amount
          FROM Invoice
          WHERE Invoice_Status <> 'Cancelled'
          ORDER BY Invoice_ID;

      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

      OPEN invoice_cursor;
      invoice_loop: LOOP
          FETCH invoice_cursor INTO v_invoice_id, v_net_amount;

           IF v_done = 1 THEN
               LEAVE invoice_loop;
           END IF;

           SELECT COALESCE(SUM(Amount), 0.00)
           INTO v_paid_amount
           FROM Payment
           WHERE Invoice_ID = v_invoice_id
             AND Payment_Status = 'Completed';

           SET v_balance = v_net_amount - v_paid_amount;

          SELECT v_invoice_id AS Invoice_ID,
                 v_net_amount AS Net_Amount,
                 v_paid_amount AS Completed_Payments,
                 v_balance AS Remaining_Balance;
      END LOOP;
      CLOSE invoice_cursor;
  END //

  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE PROCEDURE sp_record_member_payment(
      IN p_payment_id INT,
      IN p_invoice_id INT,
      IN p_amount DECIMAL(10,2),
      IN p_method VARCHAR(20),
      IN p_reference VARCHAR(80),
      OUT p_message VARCHAR(200)
  )
  BEGIN
      DECLARE v_net_amount DECIMAL(10,2);
      DECLARE v_paid_amount DECIMAL(10,2);
      DECLARE v_status VARCHAR(20);

      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
           ROLLBACK;
           SET p_message = 'Payment failed; transaction rolled back.';
           RESIGNAL;
      END;

      START TRANSACTION;

      IF p_amount IS NULL OR p_amount <= 0 THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
      END IF;

      SELECT Net_Amount, Invoice_Status
      INTO v_net_amount, v_status
      FROM Invoice
      WHERE Invoice_ID = p_invoice_id
      FOR UPDATE;

      IF v_status = 'Cancelled' THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Cannot pay a cancelled invoice';
      END IF;

      SELECT COALESCE(SUM(Amount), 0.00)
      INTO v_paid_amount
      FROM Payment
      WHERE Invoice_ID = p_invoice_id
        AND Payment_Status = 'Completed';

      IF p_amount > (v_net_amount - v_paid_amount) THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Payment exceeds remaining invoice balance';
      END IF;

      INSERT INTO Payment
          (Payment_ID, Invoice_ID, Payment_Date, Amount,
           Payment_Method, Transaction_Reference, Payment_Status)
      VALUES
          (p_payment_id, p_invoice_id, CURRENT_DATE, p_amount,
           p_method, p_reference, 'Completed');

      COMMIT;
      SET p_message = 'Payment recorded successfully.';
  END //

  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE PROCEDURE sp_record_attendance(
      IN p_attendance_id INT,
      IN p_member_id INT,
      IN p_check_in TIME,
      OUT p_message VARCHAR(200)
  )
  BEGIN
      DECLARE v_active_count INT DEFAULT 0;

      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
           ROLLBACK;
           SET p_message = 'Attendance could not be recorded.';
           RESIGNAL;
      END;

      START TRANSACTION;

      SELECT COUNT(*)
      INTO v_active_count
      FROM Membership
      WHERE Member_ID = p_member_id
        AND Membership_Status = 'Active'
        AND CURRENT_DATE BETWEEN Start_Date AND End_Date;

      IF v_active_count = 0 THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Member does not have an active membership';
      END IF;

      INSERT INTO Attendance
          (Attendance_ID, Member_ID, Attendance_Date,
           Check_In_Time, Check_Out_Time, Attendance_Status)
      VALUES
          (p_attendance_id, p_member_id, CURRENT_DATE,
           p_check_in, NULL, 'Present');

      COMMIT;
      SET p_message = 'Attendance recorded successfully.';
  END //





  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE FUNCTION fn_member_age(p_member_id INT)
  RETURNS INT
  NOT DETERMINISTIC
  READS SQL DATA
  BEGIN
      DECLARE v_dob DATE;

      DECLARE CONTINUE HANDLER FOR NOT FOUND
          SET v_dob = NULL;

      SELECT Date_of_Birth
      INTO v_dob
      FROM Member
      WHERE Member_ID = p_member_id;

      IF v_dob IS NULL THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Member not found or date of birth is missing';
      END IF;

      IF v_dob > CURRENT_DATE THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Date of birth cannot be in the future';
      END IF;

      RETURN TIMESTAMPDIFF(YEAR, v_dob, CURRENT_DATE);
  END //

  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE FUNCTION fn_invoice_balance(p_invoice_id INT)
  RETURNS DECIMAL(10,2)
  NOT DETERMINISTIC
  READS SQL DATA
  BEGIN
      DECLARE v_net_amount DECIMAL(10,2);
      DECLARE v_paid_amount DECIMAL(10,2) DEFAULT 0.00;

      DECLARE CONTINUE HANDLER FOR NOT FOUND
          SET v_net_amount = NULL;

      SELECT Net_Amount
      INTO v_net_amount
      FROM Invoice
      WHERE Invoice_ID = p_invoice_id;

      IF v_net_amount IS NULL THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Invoice not found';
      END IF;

      SELECT COALESCE(SUM(Amount), 0.00)
      INTO v_paid_amount
      FROM Payment
      WHERE Invoice_ID = p_invoice_id
        AND Payment_Status = 'Completed';

      RETURN v_net_amount - v_paid_amount;
  END //

  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE TRIGGER trg_validate_member_payment
  BEFORE INSERT ON Payment
  FOR EACH ROW
  BEGIN
      DECLARE v_net_amount DECIMAL(10,2);
      DECLARE v_paid_amount DECIMAL(10,2) DEFAULT 0.00;
      DECLARE v_invoice_status VARCHAR(20);

      IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
      END IF;

      SELECT Net_Amount, Invoice_Status
      INTO v_net_amount, v_invoice_status
      FROM Invoice
      WHERE Invoice_ID = NEW.Invoice_ID;

      IF v_invoice_status = 'Cancelled' THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Cannot pay a cancelled invoice';
      END IF;

      SELECT COALESCE(SUM(Amount), 0.00)
      INTO v_paid_amount
      FROM Payment
      WHERE Invoice_ID = NEW.Invoice_ID
        AND Payment_Status = 'Completed';

      IF NEW.Payment_Status = 'Completed'
         AND NEW.Amount > (v_net_amount - v_paid_amount) THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Payment exceeds remaining invoice balance';
      END IF;
  END //

  DELIMITER ;

USE GymManagement;
  DELIMITER //

  CREATE TRIGGER trg_update_gym_invoice_status
  AFTER INSERT ON Payment
  FOR EACH ROW
  BEGIN
      DECLARE v_net_amount DECIMAL(10,2);
      DECLARE v_paid_amount DECIMAL(10,2);

      IF NEW.Payment_Status = 'Completed' THEN
          SELECT Net_Amount
          INTO v_net_amount
          FROM Invoice
          WHERE Invoice_ID = NEW.Invoice_ID;

           SELECT COALESCE(SUM(Amount), 0.00)
           INTO v_paid_amount
           FROM Payment
           WHERE Invoice_ID = NEW.Invoice_ID
             AND Payment_Status = 'Completed';

          UPDATE Invoice
          SET Invoice_Status =
              CASE
                  WHEN v_paid_amount >= v_net_amount THEN 'Paid'
                  WHEN v_paid_amount > 0 THEN 'Partially Paid'
                  ELSE 'Unpaid'
              END
          WHERE Invoice_ID = NEW.Invoice_ID;
      END IF;
  END //

  DELIMITER ;
