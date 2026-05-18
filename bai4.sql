create database bai4_ss14;
use bai4_ss14;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);


CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active', -- 'Active', 'Inactive'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Wallets (patient_id, balance, status) VALUES
(1, 500000.00, 'Active'),    -- Test Case 1: Đủ tiền thanh toán
(2, 50000.00, 'Active'),     -- Test Case 3: Cháy ví (Chỉ có 50k, không đủ khám 200k)
(3, 1000000.00, 'Inactive'); -- Test Case 2: Nhiều tiền nhưng thẻ bị khóa


INSERT INTO Patient_Invoices (patient_id, total_due) VALUES
(1, 1500000.00), -- Đã sửa: Nợ 1.5tr để test bài Giải phóng giường bệnh
(2, 0),
(3, 0);




delimiter //
create procedure purcharge_1click 
	(p_patient_id int, p_payment_amount decimal(18, 2))
begin 
	-- truyền tra giá tiền hiện tại
	declare current_balance decimal(18, 2);
    -- truyền ví không bị khóa 
    declare is_status_active varchar(20);
	select status into is_status_active from Wallets 
	where p_patient_id = patient_id and status = 'Active';
	select balance into current_balance from Wallets 
	where p_patient_id = patient_id;
	-- nếu số tiền thanh toán lớn hơn số dư báo lỗi
	if current_balance < p_payment_amount then 
		signal sqlstate '45000' set message_text = 'Số dư không đủ để thanh toán';
	-- nếu số dư bé hơn 0 báo lỗi 
	elseif p_payment_amount < 0 then 
		signal sqlstate '45000' set message_text = 'Số tiền muốn thanh toán không được âm';
	else
		start transaction;
			update Wallets
			set balance = balance - p_payment_amount
			where patient_id = p_patient_id;
			update Patient_Invoices
			set total_due = total_due - p_payment_amount
			where patient_id = p_patient_id;
			select 'Đã  thanh toán thành công' as Done;
		commit;
	end if;
end //
delimiter ;
select * from Wallets;
select * from Patient_Invoices;
call purcharge_1click(1, 200000); -- hợp lệ
call purcharge_1click(1, 500000); -- Chặn lỗi khi số dư ví không đủ
call purcharge_1click(1, -500000);