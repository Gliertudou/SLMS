-- ============================================================
-- 新增功能：星级打分 + 评论区
-- 新增 review 表（图书评论：评分 1-5 星 + 评论内容）
-- 执行一次即可；执行前请确认已连接 SLMS 库
-- ============================================================
USE SLMS;

CREATE TABLE IF NOT EXISTS review (
    review_id   INT AUTO_INCREMENT PRIMARY KEY COMMENT '评论ID',
    book_id     INT NOT NULL COMMENT '图书ID',
    reader_id   INT NOT NULL COMMENT '读者ID',
    rating      TINYINT NOT NULL COMMENT '评分(1-5星)',
    content     VARCHAR(500) COMMENT '评论内容',
    create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
    CONSTRAINT fk_review_book   FOREIGN KEY (book_id)   REFERENCES book(book_id),
    CONSTRAINT fk_review_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5),
    INDEX idx_review_book (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书评论表';
