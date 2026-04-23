USE session3;

DROP TABLE IF EXISTS CART_ITEMS;

CREATE TABLE CART_ITEMS (
    CartItemID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT,
    ProductID INT,
    Quantity INT,
    AddedDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO CART_ITEMS (UserID, ProductID, Quantity)
VALUES 
(1, 101, 1),  
(1, 105, 2),  
(2, 101, 3);  

SELECT ProductID, Quantity, AddedDate 
FROM CART_ITEMS 
WHERE UserID = 1;

UPDATE CART_ITEMS 
SET Quantity = 5 
WHERE UserID = 1 AND ProductID = 101;

DELETE FROM CART_ITEMS 
WHERE UserID = 1 AND ProductID = 101;


/*
1. Xử lý bẫy nhập số lượng âm (Quantity = -5):
- Rủi ro: Khách hàng cố tình truyền tham số âm để khai thác lỗ hổng logic (ví dụ: làm âm tổng tiền hóa đơn).
- Đề xuất xử lý: 
  + Ở tầng Database: Nên bổ sung ràng buộc (Constraint) `CHECK (Quantity > 0)` vào cấu trúc bảng để chặn đứng mọi dữ liệu không hợp lệ từ gốc.
  + Ở tầng DML/Logic: Trước khi chạy lệnh UPDATE, ứng dụng phải kiểm tra tham số đầu vào. Nếu `Quantity <= 0`, luồng hệ thống sẽ từ chối gọi lệnh UPDATE, mà chuyển sang gọi lệnh DELETE để tự động xóa sản phẩm đó khỏi giỏ hàng.

2. Xử lý bẫy "Add to cart" mặt hàng đã có sẵn:
- Rủi ro: Nếu tiếp tục dùng lệnh INSERT, giỏ hàng sẽ bị rác dữ liệu (cùng 1 mặt hàng nhưng bị chẻ thành nhiều dòng khác nhau).
- Đề xuất xử lý: Không chèn (Insert) dòng mới. Luồng xử lý chuẩn là:
  + Dùng lệnh SELECT để kiểm tra xem cặp (UserID, ProductID) đã tồn tại chưa.
  + Nếu CHƯA có: Chạy lệnh INSERT dòng mới.
  + Nếu ĐÃ có: Chạy lệnh UPDATE để cộng dồn số lượng (VD: `SET Quantity = Quantity + số_lượng_thêm`).
  + (Mở rộng: Trong MySQL, có thể tối ưu gộp 2 bước này bằng lệnh `INSERT ... ON DUPLICATE KEY UPDATE` kết hợp việc tạo UNIQUE KEY cho cặp UserID và ProductID).

3. Ràng buộc bảo mật (Chốt chặn WHERE):
- Nguyên tắc cốt lõi trong toàn bộ các lệnh SELECT, UPDATE, DELETE phía trên là bắt buộc phải có điều kiện `WHERE UserID = [ID_người_dùng_hiện_tại]`. 
- Nếu chỉ UPDATE/DELETE theo `ProductID` hoặc `CartItemID`, hệ thống sẽ dính lỗ hổng bảo mật nghiêm trọng (IDOR), cho phép người dùng này can thiệp và làm hỏng giỏ hàng của người dùng khác.
*/