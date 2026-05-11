CREATE DATABASE ClinicWalletDB;
USE ClinicWalletDB;

CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2)
);

CREATE TABLE PatientDebts (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2)
);

INSERT INTO Wallets
VALUES
(1, 1000000),
(2, 50000);

INSERT INTO PatientDebts
VALUES
(1, 700000),
(2, 300000);

DROP PROCEDURE IF EXISTS PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi he thong';
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN

        ROLLBACK;
        SET p_message = 'Loi: So tien thanh toan phai lon hon 0';

    ELSE

        SELECT balance
        INTO v_balance
        FROM Wallets
        WHERE patient_id = p_patient_id;

        IF v_balance < p_amount THEN

            ROLLBACK;
            SET p_message = 'Loi: So du vi khong du';

        ELSE

            UPDATE Wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;

            UPDATE PatientDebts
            SET total_due = total_due - p_amount
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message = 'Thanh toan thanh cong';

        END IF;

    END IF;

END //

DELIMITER ;