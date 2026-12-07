-- ============================================================
-- 数据库：SLMS  字符集 utf8mb4
-- 登录：root / 807129
-- 说明：广州理工学院图书馆借阅管理系统建库建表 + 测试数据
-- ============================================================
DROP DATABASE IF EXISTS SLMS;
CREATE DATABASE SLMS DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE SLMS;

-- 1. 读者表
CREATE TABLE reader (
    reader_id        INT AUTO_INCREMENT PRIMARY KEY COMMENT '读者ID',
    card_no          VARCHAR(20)  NOT NULL UNIQUE COMMENT '借阅卡号(唯一)',
    phone            VARCHAR(11)  NOT NULL UNIQUE COMMENT '手机号(唯一)',
    password         VARCHAR(64)  NOT NULL COMMENT '密码(SHA-256哈希)',
    name             VARCHAR(50)  NOT NULL COMMENT '姓名',
    gender           CHAR(1)      DEFAULT '男' COMMENT '性别',
    email            VARCHAR(100) COMMENT '邮箱',
    credit_score     INT          NOT NULL DEFAULT 100 COMMENT '信用分(默认100)',
    status           TINYINT      NOT NULL DEFAULT 1 COMMENT '1正常/0停借/2注销',
    register_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    last_login_time  DATETIME     COMMENT '最后登录时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='读者表';

-- 2. 管理员表
CREATE TABLE admin (
    admin_id     INT AUTO_INCREMENT PRIMARY KEY COMMENT '管理员ID',
    username     VARCHAR(50)  NOT NULL UNIQUE COMMENT '登录名(唯一)',
    password     VARCHAR(64)  NOT NULL COMMENT '密码(SHA-256哈希)',
    real_name    VARCHAR(50)  COMMENT '姓名',
    role         TINYINT      NOT NULL DEFAULT 2 COMMENT '1超级管理员/2普通管理员',
    status       TINYINT      NOT NULL DEFAULT 1 COMMENT '1启用/0禁用',
    create_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

-- 3. 图书表
CREATE TABLE book (
    book_id          INT AUTO_INCREMENT PRIMARY KEY COMMENT '图书ID',
    isbn             VARCHAR(20)  NOT NULL UNIQUE COMMENT 'ISBN(唯一)',
    title            VARCHAR(200) NOT NULL COMMENT '书名',
    author           VARCHAR(100) COMMENT '作者',
    publisher        VARCHAR(100) COMMENT '出版社',
    category         VARCHAR(50)  COMMENT '分类',
    publish_date     DATE         COMMENT '出版日期',
    total_copies     INT          NOT NULL DEFAULT 1 COMMENT '总册数',
    borrowed_count   INT          NOT NULL DEFAULT 0 COMMENT '已借出数量',
    available_count  INT          NOT NULL DEFAULT 1 COMMENT '可借数量',
    cover            VARCHAR(200) COMMENT '封面图片路径(仅jpg/png)',
    status           TINYINT      NOT NULL DEFAULT 1 COMMENT '1上架/0下架',
    create_time      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '录入时间',
    CONSTRAINT chk_book_total     CHECK (total_copies >= borrowed_count),
    CONSTRAINT chk_book_avail_min CHECK (available_count >= 0),
    CONSTRAINT chk_book_avail_max CHECK (available_count <= total_copies)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书表';

-- 4. 借阅记录表
CREATE TABLE borrow_record (
    borrow_id    INT AUTO_INCREMENT PRIMARY KEY COMMENT '借阅ID',
    reader_id    INT      NOT NULL COMMENT '读者ID',
    book_id      INT      NOT NULL COMMENT '图书ID',
    borrow_date  DATETIME NOT NULL COMMENT '借出时间',
    due_date     DATETIME NOT NULL COMMENT '应还时间',
    return_date  DATETIME COMMENT '实际归还时间',
    renew_count  INT      NOT NULL DEFAULT 0 COMMENT '续借次数',
    status       TINYINT  NOT NULL DEFAULT 1 COMMENT '1借出/2已还/3逾期未还',
    CONSTRAINT fk_br_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    CONSTRAINT fk_br_book   FOREIGN KEY (book_id)   REFERENCES book(book_id),
    INDEX idx_br_reader (reader_id),
    INDEX idx_br_book   (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='借阅记录表';

-- 5. 预约表
CREATE TABLE reservation (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '预约ID',
    reader_id      INT      NOT NULL COMMENT '读者ID',
    book_id        INT      NOT NULL COMMENT '图书ID',
    reserve_time   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '预约时间',
    status         TINYINT  NOT NULL DEFAULT 1 COMMENT '1等待/2已通知/3已取消/4已完成',
    notify_time    DATETIME COMMENT '通知时间',
    CONSTRAINT fk_rsv_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    CONSTRAINT fk_rsv_book   FOREIGN KEY (book_id)   REFERENCES book(book_id),
    INDEX idx_rsv_reader (reader_id),
    INDEX idx_rsv_book   (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约表';

-- 6. 罚金表
CREATE TABLE fine (
    fine_id     INT AUTO_INCREMENT PRIMARY KEY COMMENT '罚金ID',
    reader_id   INT           NOT NULL COMMENT '读者ID',
    borrow_id   INT           COMMENT '关联借阅记录(可空)',
    amount      DECIMAL(10,2) NOT NULL COMMENT '罚金金额',
    status      TINYINT       NOT NULL DEFAULT 1 COMMENT '1未缴/2已缴',
    reason      VARCHAR(200)  COMMENT '原因',
    create_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '产生时间',
    pay_time    DATETIME      COMMENT '缴纳时间',
    CONSTRAINT fk_fine_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    CONSTRAINT fk_fine_borrow FOREIGN KEY (borrow_id) REFERENCES borrow_record(borrow_id),
    INDEX idx_fine_reader (reader_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='罚金表';

-- 7. 信用日志表
CREATE TABLE credit_log (
    log_id       INT AUTO_INCREMENT PRIMARY KEY COMMENT '日志ID',
    reader_id    INT          NOT NULL COMMENT '读者ID',
    change_value INT          NOT NULL COMMENT '信用分变动(正负)',
    credit_after INT          NOT NULL COMMENT '变动后信用分',
    reason       VARCHAR(200) COMMENT '变动原因',
    create_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '记录时间',
    CONSTRAINT fk_cl_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    INDEX idx_cl_reader (reader_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='信用日志表';

-- 8. 操作日志表
CREATE TABLE operation_log (
    op_id       INT AUTO_INCREMENT PRIMARY KEY COMMENT '日志ID',
    admin_id    INT          COMMENT '管理员ID(快照,不设外键以保留历史)',
    admin_name  VARCHAR(50)  COMMENT '管理员用户名',
    operation   VARCHAR(100) NOT NULL COMMENT '操作名称',
    detail      VARCHAR(500) COMMENT '操作详情',
    ip          VARCHAR(50)  COMMENT 'IP地址',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- ================= 测试数据 =================
-- 管理员（密码 SHA-256：admin123 / manager123）
INSERT INTO admin (admin_id, username, password, real_name, role, status) VALUES
(1, 'admin',   '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', '系统管理员', 1, 1),
(2, 'manager', '866485796cfa8d7c0cf7111640205b83076433547577511d81f8030ae99ecea5', '普通管理员', 2, 1);

-- 读者（密码 SHA-256：abc123）
INSERT INTO reader (reader_id, card_no, phone, password, name, gender, email, credit_score, status) VALUES
(1, 'R10001', '13800000001', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '张三', '男', 'zhangsan@example.com', 100, 1),
(2, 'R10002', '13800000002', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '李四', '女', 'lisi@example.com',      80, 1),
(3, 'R10003', '13800000003', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '王五', '男', 'wangwu@example.com',   100, 0),
(4, 'R10004', '13800000004', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '赵六', '女', 'zhaoliu@example.com', 100, 1),
(5, 'R10005', '13800000005', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '孙七', '男', 'sunqi@example.com',   100, 1);

-- 图书
INSERT INTO book (book_id, isbn, title, author, publisher, category, publish_date, total_copies, borrowed_count, available_count, cover, status) VALUES
(1, '978-7-111-00001', 'Java Web 从入门到精通', '张三丰', '清华大学出版社', '计算机', '2021-01-01', 5, 3, 2, '/images/cover/javaweb.jpg',  1),
(2, '978-7-111-00002', '数据库原理',           '李四光', '人民邮电出版社', '计算机', '2020-06-01', 3, 3, 0, '/images/cover/db.jpg',       1),
(3, '978-7-111-00003', '计算机网络',           '王五山', '机械工业出版社', '计算机', '2019-08-01', 2, 2, 0, '/images/cover/network.jpg',  1),
(4, '978-7-111-00004', '算法导论',             '赵六海', '电子工业出版社', '计算机', '2018-03-01', 4, 0, 4, '/images/cover/algo.jpg',     1),
(5, '978-7-111-00005', '数据结构',             '孙七洋', '高等教育出版社', '计算机', '2022-02-01', 1, 0, 1, '/images/cover/ds.jpg',       0),
(6, '978-7-111-00006', '操作系统',             '周八江', '清华大学出版社', '计算机', '2021-09-01', 2, 1, 1, '/images/cover/os.jpg',       1);

-- 借阅记录
INSERT INTO borrow_record (borrow_id, reader_id, book_id, borrow_date, due_date, return_date, renew_count, status) VALUES
(1,  1, 1, '2026-11-15 10:00:00', '2026-12-15 10:00:00', NULL, 0, 1),
(2,  2, 1, '2026-11-20 10:00:00', '2026-12-20 10:00:00', NULL, 0, 1),
(3,  3, 1, '2026-11-25 10:00:00', '2026-12-25 10:00:00', NULL, 0, 1),
(4,  1, 2, '2026-11-10 10:00:00', '2026-12-10 10:00:00', NULL, 0, 1),
(5,  2, 2, '2026-11-12 10:00:00', '2026-12-12 10:00:00', NULL, 0, 1),
(6,  3, 2, '2026-11-18 10:00:00', '2026-12-18 10:00:00', NULL, 0, 1),
(7,  1, 3, '2026-10-01 10:00:00', '2026-10-31 10:00:00', NULL, 0, 3),
(8,  2, 3, '2026-11-20 10:00:00', '2026-12-20 10:00:00', NULL, 0, 1),
(9,  4, 6, '2026-10-05 10:00:00', '2026-11-05 10:00:00', NULL, 0, 3),
(10, 1, 4, '2026-09-01 10:00:00', '2026-10-01 10:00:00', '2026-09-20 10:00:00', 0, 2);

-- 预约
INSERT INTO reservation (reservation_id, reader_id, book_id, reserve_time, status, notify_time) VALUES
(1, 5, 2, '2026-12-01 10:00:00', 1, NULL),
(2, 1, 3, '2026-12-02 10:00:00', 2, '2026-12-03 09:00:00');

-- 罚金
INSERT INTO fine (fine_id, reader_id, borrow_id, amount, status, reason, create_time) VALUES
(1, 4, 9, 5.00, 1, '逾期归还罚金', '2026-11-06 10:00:00');

-- 信用日志
INSERT INTO credit_log (log_id, reader_id, change_value, credit_after, reason, create_time) VALUES
(1, 1, 100, 100, '注册初始信用分', '2026-01-01 10:00:00'),
(2, 2, 100, 100, '注册初始信用分', '2026-01-02 10:00:00'),
(3, 3, 100, 100, '注册初始信用分', '2026-01-03 10:00:00'),
(4, 4, 100, 100, '注册初始信用分', '2026-01-04 10:00:00'),
(5, 5, 100, 100, '注册初始信用分', '2026-01-05 10:00:00'),
(6, 2, -20, 80,  '逾期归还扣分',   '2026-11-06 10:00:00');

-- 操作日志示例
INSERT INTO operation_log (op_id, admin_id, admin_name, operation, detail, ip, create_time) VALUES
(1, 1, 'admin', '新增图书', '新增图书《操作系统》ISBN=978-7-111-00006', '127.0.0.1', '2026-12-01 09:00:00'),
(2, 1, 'admin', '登录系统', '超级管理员登录后台', '127.0.0.1', '2026-12-01 09:01:00');
