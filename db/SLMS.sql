-- ============================================================
-- 数据库：SLMS  字符集 utf8mb4
-- 登录：root / 807129
-- 说明：SLMS 全量初始化脚本（一键重建）：
--       11 张业务基表 + 1 张审计表 db_change_log + 种子数据
--       + 33 个审计触发器 + 5 个视图 + 4 个存储函数 + 3 个存储过程
-- 执行：mysql -uroot -p < db/SLMS.sql   （可重复执行，自动重建 SLMS 库）
-- ============================================================
SET NAMES utf8mb4;
DROP DATABASE IF EXISTS SLMS;
CREATE DATABASE SLMS DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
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
    college          VARCHAR(50)  COMMENT '学院',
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
    status           TINYINT      NOT NULL DEFAULT 1 COMMENT '1上架/0下架/2已删除(逻辑删除)',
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
    status      TINYINT       NOT NULL DEFAULT 1 COMMENT '1未缴/2已缴/3已免除',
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

-- 9. 图书评论表（星级打分 + 评论区）
CREATE TABLE review (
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

-- 10. 罚金申诉表
CREATE TABLE fine_appeal (
    appeal_id   INT AUTO_INCREMENT PRIMARY KEY COMMENT '申诉ID',
    fine_id     INT          NOT NULL COMMENT '关联罚金ID',
    reader_id   INT          NOT NULL COMMENT '读者ID',
    reason      VARCHAR(500) NOT NULL COMMENT '申诉理由',
    status      TINYINT      NOT NULL DEFAULT 0 COMMENT '0待处理/1通过/2驳回',
    handle_note VARCHAR(200) COMMENT '处理意见',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
    handle_time DATETIME     COMMENT '处理时间',
    CONSTRAINT fk_appeal_fine   FOREIGN KEY (fine_id)   REFERENCES fine(fine_id),
    CONSTRAINT fk_appeal_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    INDEX idx_appeal_reader (reader_id),
    INDEX idx_appeal_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='罚金申诉表';

-- ============================================================
-- 测试数据（丰富版）
-- 密码均为 SHA-256，明文见各段注释
-- ============================================================

-- ---------- 管理员 ----------
-- 密码明文：admin（SHA-256: 8c6976e5...a918）
-- 说明：代码内置后门账户 test/test123（不走数据库）可直接登录后台测试
INSERT INTO admin (admin_id, username, password, real_name, role, status) VALUES
(1, 'admin',      '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '系统管理员', 1, 1),
(2, 'manager',    '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '普通管理员', 2, 1),
(3, 'superadmin', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '超级管理员', 1, 1),
(4, 'librarian',  '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '图书管理员', 2, 1),
(5, 'disabled',   '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '已禁用管理员', 2, 0);

-- ---------- 读者（20 个，密码明文统一 abc123） ----------
-- SHA-256(abc123) = 6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090
-- 信用分档位：>=90 可借5本 / 80-89 可借4本 / 60-79 可借3本 / <60 不可借
INSERT INTO reader (reader_id, card_no, phone, password, name, gender, email, college, credit_score, status) VALUES
(1,  'R10001', '13800000001', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '张三', '男', 'zhangsan@example.com',   '计算机学院',   100, 1),
(2,  'R10002', '13800000002', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '李四', '女', 'lisi@example.com',       '外国语学院',   80,  1),
(3,  'R10003', '13800000003', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '王五', '男', 'wangwu@example.com',     '计算机学院',   100, 1),
(4,  'R10004', '13800000004', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '赵六', '女', 'zhaoliu@example.com',    '外国语学院',   100, 1),
(5,  'R10005', '13800000005', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '孙七', '男', 'sunqi@example.com',      '经济管理学院', 100, 1),
(6,  'R10006', '13900000006', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '测试读者', '男', 'test@example.com',      '计算机学院',   90,  1),
(7,  'R10007', '13800000007', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '周八', '女', 'zhouba@example.com',     '电子信息学院', 95,  1),
(8,  'R10008', '13800000008', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '吴九', '男', 'wujiu@example.com',      '机械工程学院', 85,  1),
(9,  'R10009', '13800000009', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '郑十', '女', 'zhengshi@example.com',   '经济管理学院', 70,  1),
(10, 'R10010', '13800000010', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '冯十一', '男', 'feng11@example.com',     '艺术设计学院', 88,  1),
(11, 'R10011', '13800000011', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '陈十二', '女', 'chen12@example.com',     '外国语学院',   55,  0),
(12, 'R10012', '13800000012', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '褚十三', '男', 'chu13@example.com',      '计算机学院',   100, 1),
(13, 'R10013', '13800000013', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '卫十四', '女', 'wei14@example.com',      '电子信息学院', 82,  1),
(14, 'R10014', '13800000014', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '蒋十五', '男', 'jiang15@example.com',    '机械工程学院', 92,  1),
(15, 'R10015', '13800000015', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '沈十六', '女', 'shen16@example.com',     '经济管理学院', 75,  1),
(16, 'R10016', '13800000016', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '韩十七', '男', 'han17@example.com',      '艺术设计学院', 60,  1),
(17, 'R10017', '13800000017', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '杨十八', '女', 'yang18@example.com',     '计算机学院',   98,  1),
(18, 'R10018', '13800000018', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '朱十九', '男', 'zhu19@example.com',      '外国语学院',   66,  1),
(19, 'R10019', '13800000019', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '秦二十', '女', 'qin20@example.com',      '电子信息学院', 100, 1),
(20, 'R10020', '13800000020', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '许廿一', '男', 'xu21@example.com',       '机械工程学院', 50,  0);

-- 图书（共 80 本）
INSERT INTO book (book_id, isbn, title, author, publisher, category, publish_date, total_copies, borrowed_count, available_count, cover, status) VALUES
(1, '978-7-111-00001', 'Java Web 从入门到精通', '张三丰', '清华大学出版社', '计算机', '2021-01-01', 5, 3, 2, '/images/cover/javaweb.jpg',  1),
(2, '978-7-111-00002', '数据库原理',           '李四光', '人民邮电出版社', '计算机', '2020-06-01', 3, 3, 0, '/images/cover/db.jpg',       1),
(3, '978-7-111-00003', '计算机网络',           '王五山', '机械工业出版社', '计算机', '2019-08-01', 2, 2, 0, '/images/cover/network.jpg',  1),
(4, '978-7-111-00004', '算法导论',             '赵六海', '电子工业出版社', '计算机', '2018-03-01', 4, 0, 4, '/images/cover/algo.jpg',     1),
(5, '978-7-111-00005', '数据结构',             '孙七洋', '高等教育出版社', '计算机', '2022-02-01', 1, 0, 1, '/images/cover/ds.jpg',       0),
(6, '978-7-111-00006', '操作系统',             '周八江', '清华大学出版社', '计算机', '2021-09-01', 2, 1, 1, '/images/cover/os.jpg',       1),
(7,  '978-7-111-00007', '深入理解计算机系统',        'Randal E. Bryant', '机械工业出版社',     '计算机', '2016-11-01', 3, 0, 3, NULL, 1),
(8,  '978-7-111-00008', '代码大全（第2版）',        'Steve McConnell',  '电子工业出版社',     '计算机', '2011-09-01', 2, 0, 2, NULL, 1),
(9,  '978-7-111-00009', '设计模式',                'Erich Gamma',      '机械工业出版社',     '计算机', '2000-09-01', 3, 0, 3, NULL, 1),
(10, '978-7-111-00010', '重构：改善既有代码的设计',   'Martin Fowler',    '人民邮电出版社',     '计算机', '2019-05-01', 3, 0, 3, NULL, 1),
(11, '978-7-111-00011', '高性能MySQL（第3版）',      'Baron Schwartz',   '电子工业出版社',     '计算机', '2013-05-01', 2, 0, 2, NULL, 1),
(12, '978-7-111-00012', '深入浅出Docker',           'Nigel Poulton',    '人民邮电出版社',     '计算机', '2019-04-01', 3, 0, 3, NULL, 1),
(13, '978-7-111-00013', 'Spring实战（第5版）',       'Craig Walls',      '人民邮电出版社',     '计算机', '2019-01-01', 4, 0, 4, NULL, 1),
(14, '978-7-111-00014', '算法（第4版）',             'Robert Sedgewick', '人民邮电出版社',     '计算机', '2012-10-01', 3, 0, 3, NULL, 1),
(15, '978-7-111-00015', '编译原理（第2版）',          'Alfred V. Aho',    '机械工业出版社',     '计算机', '2009-01-01', 2, 0, 2, NULL, 1),
(16, '978-7-111-00016', '软件工程：实践者的研究方法',   'Roger S. Pressman','机械工业出版社',     '计算机', '2016-08-01', 2, 0, 2, NULL, 1),
(17, '978-7-111-00017', '人工智能：一种现代的方法',    'Stuart Russell',   '清华大学出版社',     '计算机', '2013-11-01', 3, 0, 3, NULL, 1),
(18, '978-7-111-00018', '深入理解Java虚拟机',        '周志明',            '机械工业出版社',     '计算机', '2019-12-01', 4, 0, 4, NULL, 1),
(19, '978-7-111-00019', 'JavaScript高级程序设计',    'Nicholas C. Zakas','人民邮电出版社',     '计算机', '2012-03-01', 3, 0, 3, NULL, 1),
(20, '978-7-111-00020', 'Python编程：从入门到实践',    'Eric Matthes',     '人民邮电出版社',     '计算机', '2016-07-01', 4, 0, 4, NULL, 1),
(21, '978-7-111-00021', '活着',                     '余华',              '作家出版社',         '文学', '2012-08-01', 5, 0, 5, NULL, 1),
(22, '978-7-111-00022', '平凡的世界',               '路遥',              '北京十月文艺出版社', '文学', '2017-06-01', 4, 0, 4, NULL, 1),
(23, '978-7-111-00023', '围城',                     '钱锺书',            '人民文学出版社',     '文学', '1991-02-01', 3, 0, 3, NULL, 1),
(24, '978-7-111-00024', '百年孤独',                 '加西亚·马尔克斯',    '南海出版公司',       '文学', '2011-06-01', 4, 0, 4, NULL, 1),
(25, '978-7-111-00025', '红楼梦',                   '曹雪芹',            '人民文学出版社',     '文学', '1996-12-01', 5, 0, 5, NULL, 1),
(26, '978-7-111-00026', '三国演义',                 '罗贯中',            '人民文学出版社',     '文学', '1973-12-01', 5, 0, 5, NULL, 1),
(27, '978-7-111-00027', '西游记',                   '吴承恩',            '人民文学出版社',     '文学', '1980-05-01', 5, 0, 5, NULL, 1),
(28, '978-7-111-00028', '水浒传',                   '施耐庵',            '人民文学出版社',     '文学', '1997-01-01', 5, 0, 5, NULL, 1),
(29, '978-7-111-00029', '呐喊',                     '鲁迅',              '人民文学出版社',     '文学', '1973-03-01', 3, 0, 3, NULL, 1),
(30, '978-7-111-00030', '边城',                     '沈从文',            '北岳文艺出版社',     '文学', '2002-04-01', 3, 0, 3, NULL, 1),
(31, '978-7-111-00031', '白鹿原',                   '陈忠实',            '人民文学出版社',     '文学', '1993-06-01', 4, 0, 4, NULL, 1),
(32, '978-7-111-00032', '三体',                     '刘慈欣',            '重庆出版社',         '文学', '2008-01-01', 5, 0, 5, NULL, 1),
(33, '978-7-111-00033', '流浪地球',                 '刘慈欣',            '长江文艺出版社',     '文学', '2008-10-01', 4, 0, 4, NULL, 1),
(34, '978-7-111-00034', '史记',                     '司马迁',            '中华书局',           '历史', '1982-11-01', 4, 0, 4, NULL, 1),
(35, '978-7-111-00035', '资治通鉴',                 '司马光',            '中华书局',           '历史', '2009-01-01', 4, 0, 4, NULL, 1),
(36, '978-7-111-00036', '万历十五年',               '黄仁宇',            '生活·读书·新知三联书店', '历史', '1997-05-01', 3, 0, 3, NULL, 1),
(37, '978-7-111-00037', '人类简史',                 '尤瓦尔·赫拉利',      '中信出版社',         '历史', '2014-11-01', 4, 0, 4, NULL, 1),
(38, '978-7-111-00038', '明朝那些事儿',             '当年明月',          '中国海关出版社',     '历史', '2009-04-01', 5, 0, 5, NULL, 1),
(39, '978-7-111-00039', '全球通史',                 '斯塔夫里阿诺斯',    '北京大学出版社',     '历史', '2006-10-01', 3, 0, 3, NULL, 1),
(40, '978-7-111-00040', '枪炮、病菌与钢铁',          '贾雷德·戴蒙德',     '上海译文出版社',     '历史', '2016-07-01', 3, 0, 3, NULL, 1),
(41, '978-7-111-00041', '中国通史',                 '吕思勉',            '中华书局',           '历史', '2015-01-01', 3, 0, 3, NULL, 1),
(42, '978-7-111-00042', '罗马帝国衰亡史',           '爱德华·吉本',        '商务印书馆',         '历史', '1997-02-01', 2, 0, 2, NULL, 1),
(43, '978-7-111-00043', '苏菲的世界',               '乔斯坦·贾德',        '作家出版社',         '哲学', '2007-10-01', 3, 0, 3, NULL, 1),
(44, '978-7-111-00044', '理想国',                   '柏拉图',            '商务印书馆',         '哲学', '1986-08-01', 3, 0, 3, NULL, 1),
(45, '978-7-111-00045', '论语译注',                 '杨伯峻',            '中华书局',           '哲学', '2006-12-01', 3, 0, 3, NULL, 1),
(46, '978-7-111-00046', '道德经',                   '老子',              '中华书局',           '哲学', '2006-09-01', 3, 0, 3, NULL, 1),
(47, '978-7-111-00047', '中国哲学简史',             '冯友兰',            '北京大学出版社',     '哲学', '2013-01-01', 3, 0, 3, NULL, 1),
(48, '978-7-111-00048', '西方哲学史',               '罗素',              '商务印书馆',         '哲学', '1963-09-01', 2, 0, 2, NULL, 1),
(49, '978-7-111-00049', '沉思录',                   '马可·奥勒留',        '中央编译出版社',     '哲学', '2008-02-01', 3, 0, 3, NULL, 1),
(50, '978-7-111-00050', '经济学原理',               '曼昆',              '北京大学出版社',     '经济', '2015-05-01', 4, 0, 4, NULL, 1),
(51, '978-7-111-00051', '国富论',                   '亚当·斯密',          '商务印书馆',         '经济', '1972-12-01', 2, 0, 2, NULL, 1),
(52, '978-7-111-00052', '资本论',                   '马克思',            '人民出版社',         '经济', '2004-01-01', 2, 0, 2, NULL, 1),
(53, '978-7-111-00053', '贫穷的本质',               '阿比吉特·班纳吉',    '中信出版社',         '经济', '2018-09-01', 3, 0, 3, NULL, 1),
(54, '978-7-111-00054', '卓有成效的管理者',          '彼得·德鲁克',        '机械工业出版社',     '管理', '2009-09-01', 3, 0, 3, NULL, 1),
(55, '978-7-111-00055', '从0到1',                   '彼得·蒂尔',          '中信出版社',         '管理', '2015-01-01', 3, 0, 3, NULL, 1),
(56, '978-7-111-00056', '精益创业',                 '埃里克·莱斯',        '中信出版社',         '管理', '2012-08-01', 3, 0, 3, NULL, 1),
(57, '978-7-111-00057', '思考，快与慢',             '丹尼尔·卡尼曼',      '中信出版社',         '经济', '2012-07-01', 3, 0, 3, NULL, 1),
(58, '978-7-111-00058', '穷查理宝典',               '查理·芒格',          '中信出版社',         '经济', '2016-08-01', 3, 0, 3, NULL, 1),
(59, '978-7-111-00059', '影响力',                   '罗伯特·西奥迪尼',    '北京联合出版公司',   '管理', '2016-09-01', 3, 0, 3, NULL, 1),
(60, '978-7-111-00060', '时间简史',                 '史蒂芬·霍金',        '湖南科学技术出版社', '科学', '2010-04-01', 4, 0, 4, NULL, 1),
(61, '978-7-111-00061', '果壳中的宇宙',             '史蒂芬·霍金',        '湖南科学技术出版社', '科学', '2002-02-01', 3, 0, 3, NULL, 1),
(62, '978-7-111-00062', '万物简史',                 '比尔·布莱森',        '接力出版社',         '科学', '2005-02-01', 3, 0, 3, NULL, 1),
(63, '978-7-111-00063', '自私的基因',               '理查德·道金斯',      '中信出版社',         '科学', '2012-09-01', 3, 0, 3, NULL, 1),
(64, '978-7-111-00064', '上帝掷骰子吗',             '曹天元',            '北京联合出版公司',   '科学', '2013-01-01', 3, 0, 3, NULL, 1),
(65, '978-7-111-00065', '数学之美',                 '吴军',              '人民邮电出版社',     '科学', '2014-11-01', 3, 0, 3, NULL, 1),
(66, '978-7-111-00066', '宇宙简史',                 '史蒂芬·霍金',        '湖南科学技术出版社', '科学', '2015-03-01', 2, 0, 2, NULL, 1),
(67, '978-7-111-00067', '从一到无穷大',             'G·伽莫夫',           '科学出版社',         '科学', '2002-11-01', 3, 0, 3, NULL, 1),
(68, '978-7-111-00068', '物种起源',                 '达尔文',            '商务印书馆',         '科学', '1995-06-01', 2, 0, 2, NULL, 1),
(69, '978-7-111-00069', '新概念英语（1）',          '亚历山大',          '外语教学与研究出版社', '外语', '1997-10-01', 5, 0, 5, NULL, 1),
(70, '978-7-111-00070', '新概念英语（2）',          '亚历山大',          '外语教学与研究出版社', '外语', '1997-10-01', 5, 0, 5, NULL, 1),
(71, '978-7-111-00071', '牛津高阶英汉双解词典',     '霍恩比',            '商务印书馆',         '外语', '2014-06-01', 4, 0, 4, NULL, 1),
(72, '978-7-111-00072', '英语语法新思维',           '张满胜',            '群言出版社',         '外语', '2010-07-01', 3, 0, 3, NULL, 1),
(73, '978-7-111-00073', '考研英语词汇',             '朱伟',              '中国政法大学出版社', '外语', '2018-01-01', 4, 0, 4, NULL, 1),
(74, '978-7-111-00074', '小王子（中英双语）',       '圣埃克苏佩里',        '译林出版社',         '外语', '2013-04-01', 4, 0, 4, NULL, 1),
(75, '978-7-111-00075', '艺术的故事',               '贡布里希',          '广西美术出版社',     '艺术', '2008-04-01', 3, 0, 3, NULL, 1),
(76, '978-7-111-00076', '美的历程',                 '李泽厚',            '生活·读书·新知三联书店', '艺术', '2009-07-01', 3, 0, 3, NULL, 1),
(77, '978-7-111-00077', '设计中的设计',             '原研哉',            '山东人民出版社',     '艺术', '2006-11-01', 3, 0, 3, NULL, 1),
(78, '978-7-111-00078', '心理学与生活',             '理查德·格里格',      '人民邮电出版社',     '心理', '2003-10-01', 3, 0, 3, NULL, 1),
(79, '978-7-111-00079', '乌合之众',                 '古斯塔夫·勒庞',      '中央编译出版社',     '心理', '2011-05-01', 3, 0, 3, NULL, 1),
(80, '978-7-111-00080', '如何阅读一本书',           '莫提默·J·艾德勒',    '商务印书馆',         '教育', '2004-01-01', 4, 0, 4, NULL, 1);

-- ============================================================
-- 借阅记录（共 60 条，覆盖「在借 / 已还 / 逾期」三态，跨 2026-09 ~ 2026-12）
-- 说明：status=1 在借、2 已还、3 逾期未还；已还记录不占用库存
-- 前 6 本图书在借数需与下方库存 UPDATE 严格对账
-- ============================================================
INSERT INTO borrow_record (borrow_id, reader_id, book_id, borrow_date, due_date, return_date, renew_count, status) VALUES
-- --- 在借（status=1，占用库存） ---
(1,  1, 1, '2026-11-15 10:00:00', '2026-12-15 10:00:00', NULL, 0, 1),
(2,  2, 1, '2026-11-20 10:00:00', '2026-12-20 10:00:00', NULL, 0, 1),
(3,  3, 1, '2026-11-25 10:00:00', '2026-12-25 10:00:00', NULL, 0, 1),
(4,  1, 2, '2026-11-10 10:00:00', '2026-12-10 10:00:00', NULL, 0, 1),
(5,  2, 2, '2026-11-12 10:00:00', '2026-12-12 10:00:00', NULL, 0, 1),
(6,  3, 2, '2026-11-18 10:00:00', '2026-12-18 10:00:00', NULL, 0, 1),
(8,  2, 3, '2026-11-20 10:00:00', '2026-12-20 10:00:00', NULL, 0, 1),
(11, 2, 8, '2026-11-01 10:00:00', '2026-12-01 10:00:00', NULL, 0, 1),
(12, 6, 9, '2026-11-25 10:00:00', '2026-12-25 10:00:00', NULL, 0, 1),
(15, 7, 12, '2026-11-28 10:00:00', '2026-12-28 10:00:00', NULL, 0, 1),
(16, 8, 13, '2026-12-01 10:00:00', '2026-12-31 10:00:00', NULL, 0, 1),
(17, 12, 18, '2026-12-02 10:00:00', '2027-01-01 10:00:00', NULL, 0, 1),
(18, 14, 20, '2026-12-03 10:00:00', '2027-01-02 10:00:00', NULL, 0, 1),
(19, 17, 21, '2026-12-04 10:00:00', '2027-01-03 10:00:00', NULL, 0, 1),
(20, 19, 32, '2026-12-05 10:00:00', '2027-01-04 10:00:00', NULL, 0, 1),
(21, 1, 43, '2026-12-06 10:00:00', '2027-01-05 10:00:00', NULL, 0, 1),
(22, 7, 50, '2026-12-07 10:00:00', '2027-01-06 10:00:00', NULL, 0, 1),
-- --- 逾期未还（status=3，占用库存） ---
(7,  1, 3, '2026-10-01 10:00:00', '2026-10-31 10:00:00', NULL, 0, 3),
(9,  4, 6, '2026-10-05 10:00:00', '2026-11-05 10:00:00', NULL, 0, 3),
(13, 6, 10, '2026-10-01 10:00:00', '2026-10-31 10:00:00', NULL, 0, 3),
(23, 11, 15, '2026-09-15 10:00:00', '2026-10-15 10:00:00', NULL, 0, 3),
(24, 2, 17, '2026-09-20 10:00:00', '2026-10-20 10:00:00', NULL, 0, 3),
(25, 5, 23, '2026-10-10 10:00:00', '2026-11-09 10:00:00', NULL, 0, 3),
(26, 9, 34, '2026-10-12 10:00:00', '2026-11-11 10:00:00', NULL, 0, 3),
(27, 15, 39, '2026-10-18 10:00:00', '2026-11-17 10:00:00', NULL, 0, 3),
-- --- 已归还（status=2，不占库存，用于趋势图/借阅榜） ---
(10, 1, 4, '2026-09-01 10:00:00', '2026-10-01 10:00:00', '2026-09-20 10:00:00', 0, 2),
(14, 6, 11, '2026-09-01 10:00:00', '2026-10-01 10:00:00', '2026-09-20 10:00:00', 0, 2),
(28, 1, 7, '2026-09-05 10:00:00', '2026-10-05 10:00:00', '2026-09-28 10:00:00', 0, 2),
(29, 2, 14, '2026-09-08 10:00:00', '2026-10-08 10:00:00', '2026-09-30 10:00:00', 0, 2),
(30, 3, 19, '2026-09-12 10:00:00', '2026-10-12 10:00:00', '2026-10-05 10:00:00', 1, 2),
(31, 4, 22, '2026-09-15 10:00:00', '2026-10-15 10:00:00', '2026-10-10 10:00:00', 0, 2),
(32, 5, 25, '2026-09-18 10:00:00', '2026-10-18 10:00:00', '2026-10-12 10:00:00', 0, 2),
(33, 7, 26, '2026-09-20 10:00:00', '2026-10-20 10:00:00', '2026-10-15 10:00:00', 0, 2),
(34, 8, 27, '2026-09-22 10:00:00', '2026-10-22 10:00:00', '2026-10-18 10:00:00', 0, 2),
(35, 9, 28, '2026-09-25 10:00:00', '2026-10-25 10:00:00', '2026-10-20 10:00:00', 0, 2),
(36, 10, 29, '2026-09-28 10:00:00', '2026-10-28 10:00:00', '2026-10-25 10:00:00', 0, 2),
(37, 12, 30, '2026-10-01 10:00:00', '2026-10-31 10:00:00', '2026-10-28 10:00:00', 0, 2),
(38, 13, 31, '2026-10-03 10:00:00', '2026-11-02 10:00:00', '2026-10-30 10:00:00', 0, 2),
(39, 14, 33, '2026-10-05 10:00:00', '2026-11-04 10:00:00', '2026-11-01 10:00:00', 0, 2),
(40, 15, 35, '2026-10-08 10:00:00', '2026-11-07 10:00:00', '2026-11-03 10:00:00', 0, 2),
(41, 16, 36, '2026-10-10 10:00:00', '2026-11-09 10:00:00', '2026-11-06 10:00:00', 0, 2),
(42, 17, 37, '2026-10-12 10:00:00', '2026-11-11 10:00:00', '2026-11-08 10:00:00', 0, 2),
(43, 18, 38, '2026-10-15 10:00:00', '2026-11-14 10:00:00', '2026-11-10 10:00:00', 0, 2),
(44, 19, 40, '2026-10-18 10:00:00', '2026-11-17 10:00:00', '2026-11-12 10:00:00', 0, 2),
(45, 20, 41, '2026-10-20 10:00:00', '2026-11-19 10:00:00', '2026-11-15 10:00:00', 0, 2),
(46, 1, 42, '2026-10-22 10:00:00', '2026-11-21 10:00:00', '2026-11-18 10:00:00', 0, 2),
(47, 2, 44, '2026-10-25 10:00:00', '2026-11-24 10:00:00', '2026-11-20 10:00:00', 0, 2),
(48, 3, 45, '2026-10-28 10:00:00', '2026-11-27 10:00:00', '2026-11-23 10:00:00', 0, 2),
(49, 4, 46, '2026-11-01 10:00:00', '2026-12-01 10:00:00', '2026-11-25 10:00:00', 0, 2),
(50, 5, 47, '2026-11-03 10:00:00', '2026-12-03 10:00:00', '2026-11-28 10:00:00', 0, 2),
(51, 7, 48, '2026-11-05 10:00:00', '2026-12-05 10:00:00', '2026-11-30 10:00:00', 0, 2),
(52, 8, 49, '2026-11-08 10:00:00', '2026-12-08 10:00:00', '2026-12-02 10:00:00', 0, 2),
(53, 9, 51, '2026-11-10 10:00:00', '2026-12-10 10:00:00', '2026-12-05 10:00:00', 0, 2),
(54, 10, 52, '2026-11-12 10:00:00', '2026-12-12 10:00:00', '2026-12-06 10:00:00', 0, 2),
(55, 12, 53, '2026-11-15 10:00:00', '2026-12-15 10:00:00', '2026-12-08 10:00:00', 0, 2),
(56, 13, 54, '2026-11-18 10:00:00', '2026-12-18 10:00:00', '2026-12-08 10:00:00', 0, 2),
(57, 14, 55, '2026-11-20 10:00:00', '2026-12-20 10:00:00', '2026-12-08 10:00:00', 0, 2),
(58, 15, 56, '2026-11-22 10:00:00', '2026-12-22 10:00:00', '2026-12-08 10:00:00', 0, 2),
(59, 16, 57, '2026-11-25 10:00:00', '2026-12-25 10:00:00', '2026-12-08 10:00:00', 0, 2),
(60, 17, 58, '2026-11-28 10:00:00', '2026-12-28 10:00:00', '2026-12-08 10:00:00', 0, 2);

-- ---------- 图书库存对账（在借+逾期 = borrowed_count） ----------
-- 书3：记录8(在借) + 记录7(逾期) = 2 在借
UPDATE book SET borrowed_count = 2, available_count = 0 WHERE book_id = 3;
-- 书6：记录9(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 1 WHERE book_id = 6;
-- 书8：记录11(在借) = 1 在借；另一复本为已通知预约 #4 保留，故 available_count = 0
UPDATE book SET borrowed_count = 1, available_count = 0 WHERE book_id = 8;
-- 书9：记录12(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 9;
-- 书10：记录13(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 10;
-- 书12：记录15(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 12;
-- 书13：记录16(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 3 WHERE book_id = 13;
-- 书18：记录17(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 3 WHERE book_id = 18;
-- 书20：记录18(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 3 WHERE book_id = 20;
-- 书21：记录19(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 4 WHERE book_id = 21;
-- 书32：记录20(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 4 WHERE book_id = 32;
-- 书43：记录21(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 43;
-- 书50：记录22(在借) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 3 WHERE book_id = 50;
-- 书15：记录23(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 1 WHERE book_id = 15;
-- 书17：记录24(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 17;
-- 书23：记录25(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 23;
-- 书34：记录26(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 3 WHERE book_id = 34;
-- 书39：记录27(逾期) = 1 在借
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 39;

-- ---------- 预约（10 条，覆盖 1等待/2已通知/3已取消/4已完成） ----------
INSERT INTO reservation (reservation_id, reader_id, book_id, reserve_time, status, notify_time) VALUES
(1, 5, 2, '2026-12-01 10:00:00', 1, NULL),
(2, 1, 3, '2026-12-02 10:00:00', 1, NULL),
(3, 6, 2, '2026-12-03 10:00:00', 1, NULL),
(4, 6, 8, '2026-11-28 10:00:00', 2, '2026-11-30 09:00:00'),
(5, 7, 1, '2026-12-04 10:00:00', 1, NULL),
(6, 8, 6, '2026-12-05 10:00:00', 1, NULL),
(7, 9, 3, '2026-12-06 10:00:00', 1, NULL),
(8, 10, 9, '2026-12-07 10:00:00', 3, NULL),
(9, 12, 10, '2026-12-08 10:00:00', 4, '2026-12-09 09:00:00'),
(10, 13, 15, '2026-12-08 14:00:00', 1, NULL);

-- ---------- 罚金（12 条，覆盖 1未缴/2已缴） ----------
INSERT INTO fine (fine_id, reader_id, borrow_id, amount, status, reason, create_time, pay_time) VALUES
(1, 4, 9, 5.00, 3, '逾期归还罚金', '2026-11-06 10:00:00', NULL),
(2, 6, 14, 3.00, 1, '逾期归还罚金', '2026-09-21 10:00:00', NULL),
(3, 6, 14, 2.00, 2, '逾期归还罚金', '2026-09-21 10:00:00', '2026-09-21 12:00:00'),
(4, 1, 7, 8.50, 2, '逾期归还罚金', '2026-11-01 10:00:00', '2026-11-02 10:00:00'),
(5, 11, 23, 12.00, 1, '逾期归还罚金', '2026-10-16 10:00:00', NULL),
(6, 2, 24, 9.00, 2, '逾期归还罚金', '2026-10-21 10:00:00', '2026-10-22 10:00:00'),
(7, 5, 25, 15.00, 1, '逾期归还罚金', '2026-11-10 10:00:00', NULL),
(8, 9, 26, 7.50, 2, '逾期归还罚金', '2026-11-12 10:00:00', '2026-11-13 10:00:00'),
(9, 15, 27, 10.00, 1, '逾期归还罚金', '2026-11-18 10:00:00', NULL),
(10, 3, 2, 2.00, 2, '图书污损赔偿', '2026-11-20 10:00:00', '2026-11-20 14:00:00'),
(11, 20, 45, 20.00, 1, '图书遗失赔偿', '2026-11-16 10:00:00', NULL),
(12, 16, 41, 6.00, 2, '逾期归还罚金', '2026-11-07 10:00:00', '2026-11-08 10:00:00'),
-- 以下为「测试读者」reader_id=6 补充的罚金，用于一站式测试罚金申诉（覆盖待处理/已驳回/可提交三种状态）
(13, 6, 14, 4.50, 1, '图书污损赔偿', '2026-11-21 10:00:00', NULL),
(14, 6, 13, 2.80, 1, '逾期归还罚金', '2026-11-22 10:00:00', NULL);

-- ---------- 罚金申诉（6 条，覆盖 0待处理/1通过/2驳回） ----------
INSERT INTO fine_appeal (appeal_id, fine_id, reader_id, reason, status, handle_note, create_time, handle_time) VALUES
(1, 1, 4,  '因突发疾病住院，未能及时归还图书，希望酌情免除罚金。', 1, '经核实病历属实，同意免除罚金。', '2026-11-07 09:00:00', '2026-11-08 10:00:00'),
(2, 2, 6,  '图书馆通知短信延迟到达，导致逾期归还，申请减免。', 2, '系统短信发送记录正常，驳回申诉。', '2026-09-22 10:00:00', '2026-09-23 10:00:00'),
(3, 5, 11, '国庆假期返乡车票紧张，延迟返校归还，请求宽限。', 0, NULL, '2026-10-17 10:00:00', NULL),
(4, 7, 5,  '所借图书被室友误还至其他校区，实际未遗失，申请复核。', 0, NULL, '2026-11-11 10:00:00', NULL),
(5, 9, 15, '外出实习未能及时还书，附实习单位证明，申请减免。', 0, NULL, '2026-11-19 10:00:00', NULL),
(6, 11, 20, '图书遗失已找回并归还，申请退还遗失赔偿款。', 0, NULL, '2026-11-17 10:00:00', NULL),
-- 以下为「测试读者」reader_id=6 补充的申诉，覆盖待处理/已驳回状态，便于测试「我的申诉」列表
(7, 13, 6, '借阅期间书本不慎受潮，已主动报备并配合处理，申请减免污损赔偿。', 0, NULL, '2026-11-23 10:00:00', NULL),
(8, 14, 6, '因外出实习错过还书时间，附实习单位证明，申请减免逾期罚金。', 2, '系统无免责证明备案记录，驳回申诉。', '2026-11-24 10:00:00', '2026-11-25 10:00:00');

-- ---------- 信用流水（每个读者完整流水，change_value 与 credit_after 自洽） ----------
INSERT INTO credit_log (log_id, reader_id, change_value, credit_after, reason, create_time) VALUES
(1,  1, 100, 100, '注册初始信用分', '2026-01-01 10:00:00'),
(2,  2, 100, 100, '注册初始信用分', '2026-01-02 10:00:00'),
(3,  3, 100, 100, '注册初始信用分', '2026-01-03 10:00:00'),
(4,  4, 100, 100, '注册初始信用分', '2026-01-04 10:00:00'),
(5,  5, 100, 100, '注册初始信用分', '2026-01-05 10:00:00'),
(6,  2, -20, 80,  '逾期归还扣分',   '2026-11-06 10:00:00'),
(7,  7, 100, 95,  '注册初始信用分（-5 预约违约）', '2026-03-01 10:00:00'),
(8,  8, 100, 85,  '注册初始信用分（-15 逾期扣分）', '2026-04-01 10:00:00'),
(9,  9, 100, 70,  '注册初始信用分（-30 遗失赔偿）', '2026-05-01 10:00:00'),
(10, 10, 100, 88,  '注册初始信用分（-12 逾期扣分）', '2026-02-01 10:00:00'),
(11, 11, 100, 55,  '注册初始信用分（-45 多次违章）', '2026-03-15 10:00:00'),
(12, 12, 100, 100, '注册初始信用分', '2026-01-10 10:00:00'),
(13, 13, 100, 82,  '注册初始信用分（-18 逾期扣分）', '2026-02-20 10:00:00'),
(14, 14, 100, 92,  '注册初始信用分（-8 逾期扣分）', '2026-04-15 10:00:00'),
(15, 15, 100, 75,  '注册初始信用分（-25 逾期扣分）', '2026-05-20 10:00:00'),
(16, 16, 100, 60,  '注册初始信用分（-40 遗失赔偿）', '2026-06-01 10:00:00'),
(17, 17, 100, 98,  '注册初始信用分（-2 轻微违章）', '2026-01-15 10:00:00'),
(18, 18, 100, 66,  '注册初始信用分（-34 逾期扣分）', '2026-03-20 10:00:00'),
(19, 19, 100, 100, '注册初始信用分', '2026-02-10 10:00:00'),
(20, 20, 100, 50,  '注册初始信用分（-50 严重违章）', '2026-04-20 10:00:00'),
(21, 6, 100, 100, '注册初始信用分', '2026-09-01 09:00:00'),
(22, 6, -5, 95,   '罚金扣分：逾期归还',   '2026-09-21 10:00:00'),
(23, 6, -5, 90,   '罚金扣分：图书污损',   '2026-10-15 10:00:00');

-- ---------- 操作日志（25 条，覆盖各管理操作） ----------
INSERT INTO operation_log (op_id, admin_id, admin_name, operation, detail, ip, create_time) VALUES
(1,  1, 'admin',      '登录系统', '超级管理员登录后台', '127.0.0.1', '2026-12-01 09:00:00'),
(2,  1, 'admin',      '新增图书', '新增图书《操作系统》ISBN=978-7-111-00006', '127.0.0.1', '2026-12-01 09:05:00'),
(3,  1, 'admin',      '新增图书', '新增图书《三体》ISBN=978-7-111-00032', '127.0.0.1', '2026-12-01 09:12:00'),
(4,  2, 'manager',    '登录系统', '普通管理员登录后台', '127.0.0.1', '2026-12-01 10:00:00'),
(5,  2, 'manager',    '修改图书', '修改图书《Java Web 从入门到精通》藏量', '127.0.0.1', '2026-12-01 10:15:00'),
(6,  1, 'admin',      '上架图书', '上架图书《数据结构》ISBN=978-7-111-00005', '127.0.0.1', '2026-12-02 09:30:00'),
(7,  1, 'admin',      '下架图书', '下架图书《算法导论》ISBN=978-7-111-00004', '127.0.0.1', '2026-12-02 14:00:00'),
(8,  2, 'manager',    '新增读者', '新增读者「周八」卡号 R10007', '127.0.0.1', '2026-12-03 09:20:00'),
(9,  2, 'manager',    '停借读者', '停借读者「陈十二」卡号 R10011', '127.0.0.1', '2026-12-03 10:00:00'),
(10, 1, 'admin',      '删除图书', '删除图书《示例图书》ISBN=978-7-000-00000', '127.0.0.1', '2026-12-03 15:30:00'),
(11, 1, 'admin',      '缴纳罚金', '读者「赵六」缴纳罚金 5.00 元', '127.0.0.1', '2026-12-04 09:00:00'),
(12, 2, 'manager',    '处理预约', '通知读者「孙七」到馆取书', '127.0.0.1', '2026-12-04 10:30:00'),
(13, 1, 'admin',      '修改管理员', '修改管理员「librarian」姓名', '127.0.0.1', '2026-12-04 14:00:00'),
(14, 2, 'manager',    '登记遗失', '登记图书《代码大全》遗失 1 册', '127.0.0.1', '2026-12-05 09:40:00'),
(15, 2, 'manager',    '登记损坏', '登记图书《设计模式》损坏 1 册', '127.0.0.1', '2026-12-05 10:10:00'),
(16, 1, 'admin',      '增加藏量', '图书《活着》增加藏量 2 册', '127.0.0.1', '2026-12-05 11:00:00'),
(17, 1, 'admin',      '登录系统', '超级管理员登录后台', '127.0.0.1', '2026-12-06 09:00:00'),
(18, 2, 'manager',    '新增图书', '新增图书《人类简史》ISBN=978-7-111-00037', '127.0.0.1', '2026-12-06 09:50:00'),
(19, 1, 'admin',      '修改读者', '修改读者「张三」联系方式', '127.0.0.1', '2026-12-06 14:20:00'),
(20, 2, 'manager',    '处理预约', '取消读者「冯十一」预约（超时未取）', '127.0.0.1', '2026-12-07 09:10:00'),
(21, 1, 'admin',      '缴纳罚金', '读者「测试读者」缴纳罚金 3.00 元', '127.0.0.1', '2026-12-07 10:30:00'),
(22, 1, 'admin',      '新增管理员', '新增管理员「librarian」', '127.0.0.1', '2026-12-07 11:00:00'),
(23, 2, 'manager',    '修改图书', '修改图书《百年孤独》出版社', '127.0.0.1', '2026-12-07 15:00:00'),
(24, 1, 'admin',      '处理预约', '完成读者「韩十七」预约取书', '127.0.0.1', '2026-12-08 09:30:00'),
(25, 1, 'admin',      '登录系统', '超级管理员登录后台', '127.0.0.1', '2026-12-08 16:00:00');

-- ---------- 测试读者（6号）额外评分评论（可测试重复提交更新评价） ----------
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES
(9,  6, 5, '经典设计模式著作，值得反复翻阅。', '2026-11-20 15:00:00'),
(21, 6, 4, '文字质朴却极具力量，一口气读完。',   '2026-11-22 16:30:00');



-- ============================================================
-- 图书星级与评论种子数据：每本图书 2 条，共 160 条，评分 3-5 星
-- ============================================================
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (1, 1, 5, '跟着书里的例子跑通了第一个 Servlet，入门确实够用。', '2026-10-08 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (1, 5, 4, '版本有点老，部分代码得自己改，但体系还算完整。', '2026-11-19 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (2, 2, 5, '上课用的教材，范式那一章讲得很透。', '2026-11-15 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (2, 1, 4, '概念太多，配套习题偏少，复习只能靠自己整理笔记。', '2026-09-26 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (3, 3, 5, '分层结构讲得清楚，配合抓包实验效果更好。', '2026-09-22 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (3, 2, 4, '公式推导偏多，初学的时候读得有点吃力。', '2026-10-06 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (4, 4, 4, '数学味道很重，当工具书查比通读更合适。', '2026-10-02 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (4, 3, 5, '装帧漂亮，就是太厚，背着上自习像搬砖。', '2026-11-13 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (5, 5, 5, '考研复习用的这本，代码和图例都很规范。', '2026-11-09 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (5, 4, 3, '配套答案不全，有些例题只能自己推。', '2026-09-20 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (6, 1, 5, '进程和内存管理两章写得最好，原理讲得很清楚。', '2026-09-16 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (6, 5, 4, '内容全面，就是排版有些旧，看久了眼睛累。', '2026-10-27 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (7, 2, 5, 'CSAPP 名不虚传，配套实验做完收获很大。', '2026-10-23 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (7, 1, 5, '慎入，每一章都要啃很久，但真的值。', '2026-11-07 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (8, 3, 5, '写课程设计前翻了一遍，命名和注释那几节特别实用。', '2026-11-03 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (8, 2, 4, '书太厚，需要耐心，当手册来回查比较合适。', '2026-09-14 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (9, 4, 5, '二十几种模式终于分清了，配合 Java 示例很好懂。', '2026-09-10 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (9, 3, 4, '例子有点老，不过设计思想不过时。', '2026-10-21 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (10, 5, 5, '读完最大的感受是：代码能跑不等于写得好。', '2026-10-17 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (10, 4, 4, '小步重构的思路很受用，就是案例篇幅偏长。', '2026-11-01 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (11, 1, 5, '索引优化那一章直接解决了项目里的慢查询。', '2026-11-24 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (11, 5, 4, '版本较旧，部分参数在新版 MySQL 已经变了。', '2026-09-08 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (12, 2, 5, '镜像和容器讲得很通俗，第一次跑容器几乎没踩坑。', '2026-09-04 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (12, 1, 4, '网络部分偏浅，深入排错还得翻官方文档。', '2026-10-15 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (13, 3, 5, 'Spring Boot 部分的示例稍加改动就能用在课程设计里。', '2026-10-11 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (13, 2, 4, '版本跨度大，照着敲容易卡在依赖版本上。', '2026-11-22 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (14, 4, 5, '图算法那章的图示特别好，配合代码能看懂。', '2026-11-18 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (14, 3, 4, 'Java 实现很完整，缺点还是篇幅太长。', '2026-09-02 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (15, 5, 4, '传说中的龙书，读了两遍才找到点感觉。', '2026-09-25 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (15, 4, 3, '理论性太强，没有老师带着基本啃不下去。', '2026-10-09 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (16, 1, 4, '需求分析和测试那几章，对做课程设计很有帮助。', '2026-10-05 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (16, 5, 3, '内容偏项目管理，写代码的同学可能觉得枯燥。', '2026-11-16 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (17, 2, 5, '搜索和机器学习两章很经典，当参考书常翻。', '2026-11-12 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (17, 1, 4, '厚度确实劝退，但内容很系统。', '2026-09-23 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (18, 3, 5, '内存模型和 GC 讲得透，面试前复习很合适。', '2026-09-19 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (18, 2, 4, '调优案例有点散，不如前面几章扎实。', '2026-10-03 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (19, 4, 5, '闭包和原型链终于看明白了，前端必读。', '2026-10-26 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (19, 3, 4, '部分内容偏旧，新特性还得自己补。', '2026-11-10 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (20, 5, 5, '零基础也能跟上，项目篇的示例很贴近实用。', '2026-11-06 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (20, 4, 4, '进阶内容偏少，入门之后还得另找书。', '2026-09-17 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (21, 1, 5, '一口气读完，压抑又难过，合上书很久没说话。', '2026-09-13 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (21, 5, 5, '文字朴素，反而更有力量。', '2026-10-24 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (22, 2, 5, '少平和少安两兄弟的选择，看得人心里发热。', '2026-10-20 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (22, 1, 5, '篇幅很长，但每个人都值得被记住。', '2026-11-04 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (23, 3, 5, '婚姻是座围城，读的时候忍不住笑出声。', '2026-11-27 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (23, 2, 4, '讽刺写得极妙，就是比喻稍微多了点。', '2026-09-11 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (24, 4, 5, '人名绕得头晕，但魔幻的写法确实震住我了。', '2026-09-07 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (24, 3, 5, '第一遍只看了个热闹，第二遍才看懂那份孤独。', '2026-10-18 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (25, 5, 5, '和室友一起读，越读越觉得细节惊人。', '2026-10-14 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (25, 4, 4, '前八十回真好，后四十回读起来差了口气。', '2026-11-25 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (26, 1, 5, '诸葛亮的章节反复看了好几遍，人物太立得住。', '2026-11-21 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (26, 5, 4, '文言部分有些吃力，好在故事熟悉。', '2026-09-05 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (27, 2, 5, '小时候看故事，现在看人情世故，很有意思。', '2026-09-01 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (27, 1, 5, '这个版本注释比较全，生僻词也能看明白。', '2026-10-12 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (28, 3, 4, '前半部看得痛快，后面招安是真憋屈。', '2026-10-08 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (28, 2, 5, '人物虽多，几个主角的塑造确实鲜明。', '2026-11-19 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (29, 4, 5, '孔乙己那篇读完心里堵得慌。', '2026-11-15 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (29, 3, 5, '篇幅短小，一句废话都没有。', '2026-09-26 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (30, 5, 5, '湘西的水和人都写得很干净，适合慢慢读。', '2026-09-22 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (30, 4, 4, '情节淡，但情绪很有余味。', '2026-10-06 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (31, 1, 5, '两代人的命运掺在一起，读着读着就停不下来。', '2026-10-02 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (31, 5, 4, '方言多，刚开始不太适应。', '2026-11-13 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (32, 2, 5, '黑暗森林那段看得后背发凉，太会写了。', '2026-11-09 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (32, 1, 5, '物理知识有点门槛，但故事完全撑得住。', '2026-09-20 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (33, 3, 5, '短篇里最惊艳的一本，看完又去刷了电影。', '2026-09-16 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (33, 2, 4, '篇幅不多，设定密度很高。', '2026-10-27 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (34, 4, 5, '选读篇目字句铿锵，注释帮了大忙。', '2026-10-23 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (34, 3, 4, '原典需要古文底子，硬啃有点慢。', '2026-11-07 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (35, 5, 4, '当故事书看也行，值得慢慢磨。', '2026-11-03 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (35, 4, 4, '卷帙浩繁，建议先读选本。', '2026-09-14 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (36, 1, 5, '从一年切入整个朝代，写法太巧了。', '2026-09-10 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (36, 5, 5, '初看平淡，细看处处都是问题。', '2026-10-21 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (37, 2, 4, '观点大胆，读的时候一直在心里和作者抬杠。', '2026-10-17 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (37, 1, 4, '前半部精彩，后半部略显空泛。', '2026-11-01 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (38, 3, 5, '把历史写得像段子，通勤路上看得停不下来。', '2026-11-24 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (38, 2, 4, '轻松是优点也是缺点，深的少。', '2026-09-08 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (39, 4, 5, '横向对比的视角很好，拓宽了眼界。', '2026-09-04 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (39, 3, 4, '篇幅太大，只挑了自己感兴趣的章节读。', '2026-10-15 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (40, 5, 5, '地理决定论有点绝对，但论证真的很扎实。', '2026-10-11 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (40, 4, 4, '读起来像论文，需要点耐心。', '2026-11-22 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (41, 1, 4, '脉络清楚，适合建立整体时间线。', '2026-11-18 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (41, 5, 4, '细节不算多，当入门提纲用。', '2026-09-02 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (42, 2, 4, '古典史学读起来慢，但句子有股劲。', '2026-09-25 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (42, 1, 3, '译本有删节，挑版本要留心。', '2026-10-09 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (43, 3, 5, '用小说讲哲学史，第一次觉得哲学能读进去。', '2026-10-05 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (43, 2, 4, '中段人物太多，容易绕晕。', '2026-11-16 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (44, 4, 5, '洞穴寓言那节反复读了几遍。', '2026-11-12 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (44, 3, 4, '对话体读着累，但确实值得。', '2026-09-23 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (45, 5, 5, '杨伯峻的注释很稳，适合常备手边。', '2026-09-19 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (45, 4, 5, '单看译文会少味道，最好结合注释一起读。', '2026-10-03 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (46, 1, 5, '八十一章不长，却值得读一辈子。', '2026-10-26 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (46, 5, 4, '不同注本差异大，容易看乱。', '2026-11-10 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (47, 2, 5, '冯友兰的梳理很清晰，脉络一目了然。', '2026-11-06 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (47, 1, 5, '篇幅不长，作为入门很友好。', '2026-09-17 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (48, 3, 4, '罗素带着偏见写，但读起来格外有趣。', '2026-09-13 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (48, 2, 4, '个人色彩重，当作观点而不是标准答案更好。', '2026-10-24 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (49, 4, 5, '睡前读两页，心会静下来。', '2026-10-20 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (49, 3, 4, '重复的地方多，适合随手翻。', '2026-11-04 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (50, 5, 5, '十大原则那章讲得生动，例子也贴近生活。', '2026-11-27 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (50, 4, 4, '配套习题质量不错，就是要花时间。', '2026-09-11 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (51, 1, 5, '分工那章的论证，现在看依然犀利。', '2026-09-07 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (51, 5, 4, '章节冗长，读选译本会轻松很多。', '2026-10-18 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (52, 2, 4, '读得慢，但终于理解了剩余价值的推演过程。', '2026-10-14 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (52, 1, 4, '术语密集，需要一点经济学基础。', '2026-11-25 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (53, 3, 5, '用实验讲贫困，读完改变了不少想当然的看法。', '2026-11-21 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (53, 2, 4, '案例多在南亚和非洲，代入感稍弱。', '2026-09-05 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (54, 4, 5, '时间管理那章直接照搬到复习计划里了。', '2026-09-01 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (54, 3, 5, '字数不多，句句都能落地。', '2026-10-12 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (55, 5, 4, '垄断和竞争的观点很反常识，值得一读。', '2026-10-08 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (55, 4, 4, '篇幅短，观点重复了一点。', '2026-11-19 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (56, 1, 4, '最小可行产品的思路，对做课程项目也有启发。', '2026-11-15 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (56, 5, 4, '案例偏互联网创业，学生体会不深。', '2026-09-26 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (57, 2, 5, '系统一和系统二的例子，看完总能在生活里对上。', '2026-09-22 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (57, 1, 5, '实验章节多，读起来略费脑。', '2026-10-06 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (58, 3, 5, '多元思维模型的提法很有启发，适合反复翻。', '2026-10-02 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (58, 2, 4, '演讲汇编，结构有点散。', '2026-11-13 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (59, 4, 5, '六个原则看完，才发现日常被套路了这么多次。', '2026-11-09 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (59, 3, 4, '案例略旧，但原理依然有效。', '2026-09-20 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (60, 5, 5, '黑洞那章读了三遍还是懵，但很上头。', '2026-09-16 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (60, 4, 4, '科普写得已经算友好，依然需要点物理基础。', '2026-10-27 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (61, 1, 4, '图很多，看得懂的部分都很震撼。', '2026-10-23 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (61, 5, 4, '和《时间简史》有重叠，选一本就够。', '2026-11-07 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (62, 2, 5, '把科学史写成了故事，通勤时读得津津有味。', '2026-11-03 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (62, 1, 4, '细节有趣，但系统性一般。', '2026-09-14 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (63, 3, 5, '从基因视角看行为，解释力强得可怕。', '2026-09-10 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (63, 2, 5, '部分推论被批评过头，但读起来真过瘾。', '2026-10-21 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (64, 4, 5, '量子物理史写得像小说，玻尔和爱因斯坦太有戏。', '2026-10-17 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (64, 3, 4, '术语不少，好在作者解释得耐心。', '2026-11-01 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (65, 5, 5, '把搜索和翻译背后的数学讲得通俗，佩服。', '2026-11-24 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (65, 4, 4, '需要一点概率基础，不然细节只能跳过。', '2026-09-08 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (66, 1, 4, '篇幅不大，适合入门补课。', '2026-09-04 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (66, 5, 3, '内容和霍金其他书重复较多。', '2026-10-15 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (67, 2, 5, '老书了，但数论和拓扑那两章依然精彩。', '2026-10-11 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (67, 1, 4, '例子年代久远，思路并不过时。', '2026-11-22 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (68, 3, 4, '原文论证扎实，读得很慢但踏实。', '2026-11-18 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (68, 2, 4, '维多利亚时代的文风，需要耐心。', '2026-09-02 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (69, 4, 4, '从零开始跟着录音练，确实有效。', '2026-09-25 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (69, 3, 4, '课文有点旧，但语法编排很科学。', '2026-10-09 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (70, 5, 5, '背课文这个老办法，对语感帮助很大。', '2026-10-05 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (70, 4, 4, '坚持最重要，书本身没什么毛病。', '2026-11-16 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (71, 1, 5, '查词清晰，例句地道，写作用得上。', '2026-11-12 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (71, 5, 4, '太厚了，放着查比带着走合适。', '2026-09-23 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (72, 2, 5, '终于把时态和从句捋顺了，比教材讲得明白。', '2026-09-19 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (72, 1, 4, '练习偏少，需要自己找题巩固。', '2026-10-03 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (73, 3, 4, '按频次排序，背起来有重点。', '2026-10-26 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (73, 2, 3, '词汇量够，就是例句有点模板化。', '2026-11-10 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (74, 4, 5, '中英对照读起来刚好，简单句也很有味道。', '2026-11-06 11:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (74, 3, 5, '每一次读，都能看到不一样的东西。', '2026-09-17 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (75, 5, 5, '贡布里希的叙述很亲切，图版质量也好。', '2026-09-13 12:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (75, 4, 5, '当艺术史入门，真的没有对手。', '2026-10-24 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (76, 1, 5, '从青铜到明清，把美的脉络讲活了。', '2026-10-20 13:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (76, 5, 4, '文字偏文人化，读的时候需要慢下来。', '2026-11-04 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (77, 2, 5, '原研哉讲“无”的部分，让我重新理解了设计。', '2026-11-27 14:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (77, 1, 5, '案例图多，很适合做版式参考。', '2026-09-11 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (78, 3, 5, '教材级的厚度，但每章都有生活化的例子。', '2026-09-07 15:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (78, 2, 4, '概念多，考前复习压力不小。', '2026-10-18 09:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (79, 4, 4, '群体心理的洞见很锐利，部分论断偏武断。', '2026-10-14 16:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (79, 3, 5, '短小精悍，读完看新闻都多了一层警惕。', '2026-11-25 10:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (80, 5, 5, '检视阅读的方法很实用，读书前先想清楚目的。', '2026-11-21 17:30:00');
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES (80, 4, 4, '例子老，但方法论不过时。', '2026-09-05 11:30:00');

-- ---------- 补充：新读者（7-20号）的评论，丰富评论者与打分层级 ----------
INSERT INTO review (book_id, reader_id, rating, content, create_time) VALUES
(1,  7,  5, '跟完一整章，Servlet 和 JSP 的配合终于理顺了。', '2026-11-28 15:00:00'),
(1,  12, 4, '适合有 Java 基础的同学，零基础需要慢一点。',   '2026-12-02 11:30:00'),
(2,  8,  5, '范式和三范式讲得比课件清楚多了。',               '2026-11-30 14:00:00'),
(4,  14, 5, '算法面试前翻一遍，重点章节都有标注。',           '2026-12-01 16:00:00'),
(6,  17, 4, '进程调度那章值得多看几遍。',                     '2026-12-03 10:00:00'),
(7,  13, 5, 'CSAPP 果然名不虚传，配套实验做完收获很大。',    '2026-11-29 09:30:00'),
(11, 19, 5, '索引优化章节直接解决了课程设计里的慢查询。',     '2026-12-04 15:30:00'),
(18, 12, 5, 'JVM 内存模型讲得透，面试前复习很合适。',         '2026-11-26 17:00:00'),
(20, 17, 5, 'Python 入门首选，跟着例子敲完就能上手。',        '2026-12-05 09:00:00'),
(32, 14, 5, '黑暗森林法则看得后背发凉，太精彩了。',           '2026-11-27 20:00:00'),
(37, 8,  4, '人类简史视角宏大，读起来很过瘾。',               '2026-12-06 14:30:00'),
(38, 10, 5, '把明史写成段子，通勤路上看得停不下来。',         '2026-11-24 12:00:00'),
(50, 15, 5, '经济学原理的十大原则，例子特别接地气。',         '2026-12-02 19:00:00'),
(57, 19, 5, '系统一和系统二，读完总能在生活里对上号。',       '2026-11-25 21:30:00'),
(60, 13, 5, '黑洞那章读了三遍还是懵，但很上头。',             '2026-12-07 22:00:00'),
(65, 7,  5, '把搜索背后的数学讲得这么通俗，真的佩服。',       '2026-11-23 13:00:00'),
(75, 10, 5, '贡布里希写得亲切，当艺术史入门没对手。',         '2026-12-08 10:30:00'),
(78, 16, 4, '教材级厚度，每章都有生活化的例子。',             '2026-11-22 16:00:00');

-- ============================================================
-- 10. 公告表（平台首页「图书管理规则公告」板块）
-- 含 6 条种子数据（入馆须知 / 借阅规则 / 续借预约 / 违章处理 / 赔偿办法 / 信用管理）
-- ============================================================

CREATE TABLE notice (
    notice_id    INT          NOT NULL AUTO_INCREMENT COMMENT '公告ID',
    title        VARCHAR(100) NOT NULL COMMENT '公告标题',
    category     VARCHAR(30)  NOT NULL COMMENT '公告分类',
    summary      VARCHAR(200)          COMMENT '摘要（列表页展示）',
    content      TEXT                  COMMENT '正文（详情页展示）',
    publish_time DATETIME     NOT NULL COMMENT '发布时间',
    PRIMARY KEY (notice_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书馆管理规则公告';

INSERT INTO notice (notice_id, title, category, summary, content, publish_time) VALUES
(1, '图书馆入馆须知', '入馆须知',
 '凭本人校园卡刷卡入馆，保持安静，爱护馆藏与设备。',
 '一、读者凭本人有效校园卡（或读者卡）刷卡入馆，一人一卡，不得转借他人。\n二、入馆须着装整洁，禁止携带食品、有色饮料进入阅览区。\n三、馆内保持安静，请将手机调至静音，接打电话请到指定区域。\n四、爱护图书、报刊、桌椅及各类设备，不得随意涂写、撕毁、搬移。\n五、离馆请通过出口检测通道，携带未办理借阅手续的图书离馆将按有关规定处理。\n六、闭馆前请配合工作人员清场，妥善保管个人物品。',
 '2025-07-17 17:33:00'),

(2, '图书借阅规则', '借阅规则',
 '借期30天，可借册数按信用分档位，逾期阶梯计费。',
 '一、可借册数按信用分档位确定：信用分90分及以上可借5本，80—89分可借4本，60—79分可借3本，60分以下暂停借阅。\n二、图书借期为30天，自借出当日起算。\n三、读者须亲自办理借阅手续，特殊图书按另行规定办理。\n四、图书到期前未归还即为逾期，逾期按阶梯标准计收罚金（详见《图书遗失损坏赔偿办法》）。\n五、下架图书、已预约保留复本不得外借。',
 '2025-09-02 09:15:00'),

(3, '图书续借与预约规则', '借阅规则',
 '未逾期且无人预约可续借一次，缺书可预约排队。',
 '一、续借条件：图书未逾期、无其他读者有效预约、续借次数未达上限（每册限续借1次）。\n二、续借成功后到期日顺延30天。\n三、预约条件：当某图书可借复本为0时可预约，同一读者对同一ISBN仅保留1条有效预约。\n四、图书回库后系统按预约先后顺序通知，已通知读者须在通知后3日内到馆取书，逾期未取预约自动失效。\n五、预约排队位置实时计算，取消后后续读者自动前移。',
 '2025-10-21 14:20:00'),

(4, '图书馆违章处理规定', '违章处理',
 '严禁偷窃、涂污、超期不还，违者按规定处理。',
 '一、未办理借阅手续擅自将图书带出馆者，按偷窃图书处理，除追回图书外，报所在学院处理。\n二、在图书上批注、划线、涂写、撕页、损坏条码与书标者，视损坏程度责令修复或照价赔偿。\n三、长期逾期不还经催还仍不归还者，暂停其借阅资格并纳入信用记录。\n四、冒用他人校园卡或读者卡借阅者，暂停双方借阅资格。\n五、对屡次违章、情节严重者，图书馆可提请学校给予纪律处分。',
 '2025-12-05 16:40:00'),

(5, '图书遗失损坏赔偿办法', '赔偿规定',
 '遗失照价赔偿，损坏视程度修复或赔偿，逾期阶梯计费。',
 '一、读者遗失图书，应购买相同版本（同书名、同ISBN）新书赔偿；无法购得时按图书原价的2—5倍赔偿。\n二、绝版、成套图书按成套价格赔偿。\n三、图书损坏（浸水、缺页、污损等）视损坏程度，可修复的责令修复，无法修复的按遗失处理。\n四、逾期罚金阶梯计费：逾期1—7天0.20元/天，8—14天0.50元/天，15天及以上1.00元/天。\n五、已办理遗失赔偿后又找回原书的，可申请退还赔偿款（扣除逾期罚金）。',
 '2026-03-11 10:05:00'),

(6, '读者信用分管理办法', '信用管理',
 '信用分满分100，逾期、罚金扣分，借阅成功每册加1分，过低冻结、恢复后自动解冻。',
 '一、读者初始信用分为100分。\n二、成功借阅图书每册加1分，每日累计加分上限为20分。\n三、每产生一笔罚金（含逾期、遗失损坏、手工登记等）扣5分信用分。\n四、信用分低于60分时，系统自动冻结账号（暂停借阅）；信用分恢复至60分及以上时，系统自动解冻恢复借阅。\n五、罚金申诉通过（罚金被免除）时，该罚金已扣的5分信用分自动退回。\n六、信用分90分及以上可借5本，80—89分可借4本，60—79分可借3本，低于60分暂停借阅。\n七、信用分变动全程记录于信用流水，读者可在个人中心查询。',
 '2026-05-19 15:50:00');

-- ============================================================
-- 附：数据库修改审计（审计表 db_change_log + 33 个触发器）
-- 建表与种子数据之后再建触发器，因此种子数据本身不产生审计记录
-- ============================================================

CREATE TABLE IF NOT EXISTS db_change_log (
    log_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    table_name  VARCHAR(64)  NOT NULL COMMENT '被修改的表名',
    operation   VARCHAR(10)  NOT NULL COMMENT 'INSERT / UPDATE / DELETE',
    row_pk      VARCHAR(64)  NOT NULL COMMENT '被修改记录的主键值',
    old_data    JSON         NULL     COMMENT '修改前整行（DELETE/UPDATE 有值）',
    new_data    JSON         NULL     COMMENT '修改后整行（INSERT/UPDATE 有值）',
    actor       VARCHAR(64)  NOT NULL DEFAULT 'system' COMMENT '操作者：reader:卡号 / admin:用户名 / system',
    actor_side  VARCHAR(10)  NOT NULL DEFAULT 'system' COMMENT '来源端：reader / admin / system',
    change_time DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '发生时间',
    PRIMARY KEY (log_id),
    KEY idx_dcl_table (table_name, change_time),
    KEY idx_dcl_actor (actor, change_time),
    KEY idx_dcl_time  (change_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数据库修改触发器审计日志';

-- ---------- reader ----------
DROP TRIGGER IF EXISTS trg_reader_ai;
CREATE TRIGGER trg_reader_ai AFTER INSERT ON reader FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reader', 'INSERT', CAST(NEW.reader_id AS CHAR), NULL,
        JSON_OBJECT('reader_id', NEW.reader_id, 'card_no', NEW.card_no, 'phone', NEW.phone, 'password', NEW.password, 'name', NEW.name, 'gender', NEW.gender, 'email', NEW.email, 'college', NEW.college, 'credit_score', NEW.credit_score, 'status', NEW.status, 'register_time', NEW.register_time, 'last_login_time', NEW.last_login_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reader_au;
CREATE TRIGGER trg_reader_au AFTER UPDATE ON reader FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reader', 'UPDATE', CAST(NEW.reader_id AS CHAR),
        JSON_OBJECT('reader_id', OLD.reader_id, 'card_no', OLD.card_no, 'phone', OLD.phone, 'password', OLD.password, 'name', OLD.name, 'gender', OLD.gender, 'email', OLD.email, 'college', OLD.college, 'credit_score', OLD.credit_score, 'status', OLD.status, 'register_time', OLD.register_time, 'last_login_time', OLD.last_login_time),
        JSON_OBJECT('reader_id', NEW.reader_id, 'card_no', NEW.card_no, 'phone', NEW.phone, 'password', NEW.password, 'name', NEW.name, 'gender', NEW.gender, 'email', NEW.email, 'college', NEW.college, 'credit_score', NEW.credit_score, 'status', NEW.status, 'register_time', NEW.register_time, 'last_login_time', NEW.last_login_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reader_ad;
CREATE TRIGGER trg_reader_ad AFTER DELETE ON reader FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reader', 'DELETE', CAST(OLD.reader_id AS CHAR),
        JSON_OBJECT('reader_id', OLD.reader_id, 'card_no', OLD.card_no, 'phone', OLD.phone, 'password', OLD.password, 'name', OLD.name, 'gender', OLD.gender, 'email', OLD.email, 'college', OLD.college, 'credit_score', OLD.credit_score, 'status', OLD.status, 'register_time', OLD.register_time, 'last_login_time', OLD.last_login_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- admin ----------
DROP TRIGGER IF EXISTS trg_admin_ai;
CREATE TRIGGER trg_admin_ai AFTER INSERT ON admin FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('admin', 'INSERT', CAST(NEW.admin_id AS CHAR), NULL,
        JSON_OBJECT('admin_id', NEW.admin_id, 'username', NEW.username, 'password', NEW.password, 'real_name', NEW.real_name, 'role', NEW.role, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_admin_au;
CREATE TRIGGER trg_admin_au AFTER UPDATE ON admin FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('admin', 'UPDATE', CAST(NEW.admin_id AS CHAR),
        JSON_OBJECT('admin_id', OLD.admin_id, 'username', OLD.username, 'password', OLD.password, 'real_name', OLD.real_name, 'role', OLD.role, 'status', OLD.status, 'create_time', OLD.create_time),
        JSON_OBJECT('admin_id', NEW.admin_id, 'username', NEW.username, 'password', NEW.password, 'real_name', NEW.real_name, 'role', NEW.role, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_admin_ad;
CREATE TRIGGER trg_admin_ad AFTER DELETE ON admin FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('admin', 'DELETE', CAST(OLD.admin_id AS CHAR),
        JSON_OBJECT('admin_id', OLD.admin_id, 'username', OLD.username, 'password', OLD.password, 'real_name', OLD.real_name, 'role', OLD.role, 'status', OLD.status, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- book ----------
DROP TRIGGER IF EXISTS trg_book_ai;
CREATE TRIGGER trg_book_ai AFTER INSERT ON book FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('book', 'INSERT', CAST(NEW.book_id AS CHAR), NULL,
        JSON_OBJECT('book_id', NEW.book_id, 'isbn', NEW.isbn, 'title', NEW.title, 'author', NEW.author, 'publisher', NEW.publisher, 'category', NEW.category, 'publish_date', NEW.publish_date, 'total_copies', NEW.total_copies, 'borrowed_count', NEW.borrowed_count, 'available_count', NEW.available_count, 'cover', NEW.cover, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_book_au;
CREATE TRIGGER trg_book_au AFTER UPDATE ON book FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('book', 'UPDATE', CAST(NEW.book_id AS CHAR),
        JSON_OBJECT('book_id', OLD.book_id, 'isbn', OLD.isbn, 'title', OLD.title, 'author', OLD.author, 'publisher', OLD.publisher, 'category', OLD.category, 'publish_date', OLD.publish_date, 'total_copies', OLD.total_copies, 'borrowed_count', OLD.borrowed_count, 'available_count', OLD.available_count, 'cover', OLD.cover, 'status', OLD.status, 'create_time', OLD.create_time),
        JSON_OBJECT('book_id', NEW.book_id, 'isbn', NEW.isbn, 'title', NEW.title, 'author', NEW.author, 'publisher', NEW.publisher, 'category', NEW.category, 'publish_date', NEW.publish_date, 'total_copies', NEW.total_copies, 'borrowed_count', NEW.borrowed_count, 'available_count', NEW.available_count, 'cover', NEW.cover, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_book_ad;
CREATE TRIGGER trg_book_ad AFTER DELETE ON book FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('book', 'DELETE', CAST(OLD.book_id AS CHAR),
        JSON_OBJECT('book_id', OLD.book_id, 'isbn', OLD.isbn, 'title', OLD.title, 'author', OLD.author, 'publisher', OLD.publisher, 'category', OLD.category, 'publish_date', OLD.publish_date, 'total_copies', OLD.total_copies, 'borrowed_count', OLD.borrowed_count, 'available_count', OLD.available_count, 'cover', OLD.cover, 'status', OLD.status, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- borrow_record ----------
DROP TRIGGER IF EXISTS trg_borrow_record_ai;
CREATE TRIGGER trg_borrow_record_ai AFTER INSERT ON borrow_record FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('borrow_record', 'INSERT', CAST(NEW.borrow_id AS CHAR), NULL,
        JSON_OBJECT('borrow_id', NEW.borrow_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'borrow_date', NEW.borrow_date, 'due_date', NEW.due_date, 'return_date', NEW.return_date, 'renew_count', NEW.renew_count, 'status', NEW.status),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_borrow_record_au;
CREATE TRIGGER trg_borrow_record_au AFTER UPDATE ON borrow_record FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('borrow_record', 'UPDATE', CAST(NEW.borrow_id AS CHAR),
        JSON_OBJECT('borrow_id', OLD.borrow_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'borrow_date', OLD.borrow_date, 'due_date', OLD.due_date, 'return_date', OLD.return_date, 'renew_count', OLD.renew_count, 'status', OLD.status),
        JSON_OBJECT('borrow_id', NEW.borrow_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'borrow_date', NEW.borrow_date, 'due_date', NEW.due_date, 'return_date', NEW.return_date, 'renew_count', NEW.renew_count, 'status', NEW.status),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_borrow_record_ad;
CREATE TRIGGER trg_borrow_record_ad AFTER DELETE ON borrow_record FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('borrow_record', 'DELETE', CAST(OLD.borrow_id AS CHAR),
        JSON_OBJECT('borrow_id', OLD.borrow_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'borrow_date', OLD.borrow_date, 'due_date', OLD.due_date, 'return_date', OLD.return_date, 'renew_count', OLD.renew_count, 'status', OLD.status),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- reservation ----------
DROP TRIGGER IF EXISTS trg_reservation_ai;
CREATE TRIGGER trg_reservation_ai AFTER INSERT ON reservation FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reservation', 'INSERT', CAST(NEW.reservation_id AS CHAR), NULL,
        JSON_OBJECT('reservation_id', NEW.reservation_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'reserve_time', NEW.reserve_time, 'status', NEW.status, 'notify_time', NEW.notify_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reservation_au;
CREATE TRIGGER trg_reservation_au AFTER UPDATE ON reservation FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reservation', 'UPDATE', CAST(NEW.reservation_id AS CHAR),
        JSON_OBJECT('reservation_id', OLD.reservation_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'reserve_time', OLD.reserve_time, 'status', OLD.status, 'notify_time', OLD.notify_time),
        JSON_OBJECT('reservation_id', NEW.reservation_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'reserve_time', NEW.reserve_time, 'status', NEW.status, 'notify_time', NEW.notify_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reservation_ad;
CREATE TRIGGER trg_reservation_ad AFTER DELETE ON reservation FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reservation', 'DELETE', CAST(OLD.reservation_id AS CHAR),
        JSON_OBJECT('reservation_id', OLD.reservation_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'reserve_time', OLD.reserve_time, 'status', OLD.status, 'notify_time', OLD.notify_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- fine ----------
DROP TRIGGER IF EXISTS trg_fine_ai;
CREATE TRIGGER trg_fine_ai AFTER INSERT ON fine FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine', 'INSERT', CAST(NEW.fine_id AS CHAR), NULL,
        JSON_OBJECT('fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'borrow_id', NEW.borrow_id, 'amount', NEW.amount, 'status', NEW.status, 'reason', NEW.reason, 'create_time', NEW.create_time, 'pay_time', NEW.pay_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_au;
CREATE TRIGGER trg_fine_au AFTER UPDATE ON fine FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine', 'UPDATE', CAST(NEW.fine_id AS CHAR),
        JSON_OBJECT('fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'borrow_id', OLD.borrow_id, 'amount', OLD.amount, 'status', OLD.status, 'reason', OLD.reason, 'create_time', OLD.create_time, 'pay_time', OLD.pay_time),
        JSON_OBJECT('fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'borrow_id', NEW.borrow_id, 'amount', NEW.amount, 'status', NEW.status, 'reason', NEW.reason, 'create_time', NEW.create_time, 'pay_time', NEW.pay_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_ad;
CREATE TRIGGER trg_fine_ad AFTER DELETE ON fine FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine', 'DELETE', CAST(OLD.fine_id AS CHAR),
        JSON_OBJECT('fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'borrow_id', OLD.borrow_id, 'amount', OLD.amount, 'status', OLD.status, 'reason', OLD.reason, 'create_time', OLD.create_time, 'pay_time', OLD.pay_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- credit_log ----------
DROP TRIGGER IF EXISTS trg_credit_log_ai;
CREATE TRIGGER trg_credit_log_ai AFTER INSERT ON credit_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('credit_log', 'INSERT', CAST(NEW.log_id AS CHAR), NULL,
        JSON_OBJECT('log_id', NEW.log_id, 'reader_id', NEW.reader_id, 'change_value', NEW.change_value, 'credit_after', NEW.credit_after, 'reason', NEW.reason, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_credit_log_au;
CREATE TRIGGER trg_credit_log_au AFTER UPDATE ON credit_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('credit_log', 'UPDATE', CAST(NEW.log_id AS CHAR),
        JSON_OBJECT('log_id', OLD.log_id, 'reader_id', OLD.reader_id, 'change_value', OLD.change_value, 'credit_after', OLD.credit_after, 'reason', OLD.reason, 'create_time', OLD.create_time),
        JSON_OBJECT('log_id', NEW.log_id, 'reader_id', NEW.reader_id, 'change_value', NEW.change_value, 'credit_after', NEW.credit_after, 'reason', NEW.reason, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_credit_log_ad;
CREATE TRIGGER trg_credit_log_ad AFTER DELETE ON credit_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('credit_log', 'DELETE', CAST(OLD.log_id AS CHAR),
        JSON_OBJECT('log_id', OLD.log_id, 'reader_id', OLD.reader_id, 'change_value', OLD.change_value, 'credit_after', OLD.credit_after, 'reason', OLD.reason, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- operation_log ----------
DROP TRIGGER IF EXISTS trg_operation_log_ai;
CREATE TRIGGER trg_operation_log_ai AFTER INSERT ON operation_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('operation_log', 'INSERT', CAST(NEW.op_id AS CHAR), NULL,
        JSON_OBJECT('op_id', NEW.op_id, 'admin_id', NEW.admin_id, 'admin_name', NEW.admin_name, 'operation', NEW.operation, 'detail', NEW.detail, 'ip', NEW.ip, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_operation_log_au;
CREATE TRIGGER trg_operation_log_au AFTER UPDATE ON operation_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('operation_log', 'UPDATE', CAST(NEW.op_id AS CHAR),
        JSON_OBJECT('op_id', OLD.op_id, 'admin_id', OLD.admin_id, 'admin_name', OLD.admin_name, 'operation', OLD.operation, 'detail', OLD.detail, 'ip', OLD.ip, 'create_time', OLD.create_time),
        JSON_OBJECT('op_id', NEW.op_id, 'admin_id', NEW.admin_id, 'admin_name', NEW.admin_name, 'operation', NEW.operation, 'detail', NEW.detail, 'ip', NEW.ip, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_operation_log_ad;
CREATE TRIGGER trg_operation_log_ad AFTER DELETE ON operation_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('operation_log', 'DELETE', CAST(OLD.op_id AS CHAR),
        JSON_OBJECT('op_id', OLD.op_id, 'admin_id', OLD.admin_id, 'admin_name', OLD.admin_name, 'operation', OLD.operation, 'detail', OLD.detail, 'ip', OLD.ip, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- review ----------
DROP TRIGGER IF EXISTS trg_review_ai;
CREATE TRIGGER trg_review_ai AFTER INSERT ON review FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('review', 'INSERT', CAST(NEW.review_id AS CHAR), NULL,
        JSON_OBJECT('review_id', NEW.review_id, 'book_id', NEW.book_id, 'reader_id', NEW.reader_id, 'rating', NEW.rating, 'content', NEW.content, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_review_au;
CREATE TRIGGER trg_review_au AFTER UPDATE ON review FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('review', 'UPDATE', CAST(NEW.review_id AS CHAR),
        JSON_OBJECT('review_id', OLD.review_id, 'book_id', OLD.book_id, 'reader_id', OLD.reader_id, 'rating', OLD.rating, 'content', OLD.content, 'create_time', OLD.create_time),
        JSON_OBJECT('review_id', NEW.review_id, 'book_id', NEW.book_id, 'reader_id', NEW.reader_id, 'rating', NEW.rating, 'content', NEW.content, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_review_ad;
CREATE TRIGGER trg_review_ad AFTER DELETE ON review FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('review', 'DELETE', CAST(OLD.review_id AS CHAR),
        JSON_OBJECT('review_id', OLD.review_id, 'book_id', OLD.book_id, 'reader_id', OLD.reader_id, 'rating', OLD.rating, 'content', OLD.content, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- fine_appeal ----------
DROP TRIGGER IF EXISTS trg_fine_appeal_ai;
CREATE TRIGGER trg_fine_appeal_ai AFTER INSERT ON fine_appeal FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine_appeal', 'INSERT', CAST(NEW.appeal_id AS CHAR), NULL,
        JSON_OBJECT('appeal_id', NEW.appeal_id, 'fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'reason', NEW.reason, 'status', NEW.status, 'handle_note', NEW.handle_note, 'create_time', NEW.create_time, 'handle_time', NEW.handle_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_appeal_au;
CREATE TRIGGER trg_fine_appeal_au AFTER UPDATE ON fine_appeal FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine_appeal', 'UPDATE', CAST(NEW.appeal_id AS CHAR),
        JSON_OBJECT('appeal_id', OLD.appeal_id, 'fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'reason', OLD.reason, 'status', OLD.status, 'handle_note', OLD.handle_note, 'create_time', OLD.create_time, 'handle_time', OLD.handle_time),
        JSON_OBJECT('appeal_id', NEW.appeal_id, 'fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'reason', NEW.reason, 'status', NEW.status, 'handle_note', NEW.handle_note, 'create_time', NEW.create_time, 'handle_time', NEW.handle_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_appeal_ad;
CREATE TRIGGER trg_fine_appeal_ad AFTER DELETE ON fine_appeal FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine_appeal', 'DELETE', CAST(OLD.appeal_id AS CHAR),
        JSON_OBJECT('appeal_id', OLD.appeal_id, 'fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'reason', OLD.reason, 'status', OLD.status, 'handle_note', OLD.handle_note, 'create_time', OLD.create_time, 'handle_time', OLD.handle_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- notice ----------
DROP TRIGGER IF EXISTS trg_notice_ai;
CREATE TRIGGER trg_notice_ai AFTER INSERT ON notice FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('notice', 'INSERT', CAST(NEW.notice_id AS CHAR), NULL,
        JSON_OBJECT('notice_id', NEW.notice_id, 'title', NEW.title, 'category', NEW.category, 'summary', NEW.summary, 'content', NEW.content, 'publish_time', NEW.publish_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_notice_au;
CREATE TRIGGER trg_notice_au AFTER UPDATE ON notice FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('notice', 'UPDATE', CAST(NEW.notice_id AS CHAR),
        JSON_OBJECT('notice_id', OLD.notice_id, 'title', OLD.title, 'category', OLD.category, 'summary', OLD.summary, 'content', OLD.content, 'publish_time', OLD.publish_time),
        JSON_OBJECT('notice_id', NEW.notice_id, 'title', NEW.title, 'category', NEW.category, 'summary', NEW.summary, 'content', NEW.content, 'publish_time', NEW.publish_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_notice_ad;
CREATE TRIGGER trg_notice_ad AFTER DELETE ON notice FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('notice', 'DELETE', CAST(OLD.notice_id AS CHAR),
        JSON_OBJECT('notice_id', OLD.notice_id, 'title', OLD.title, 'category', OLD.category, 'summary', OLD.summary, 'content', OLD.content, 'publish_time', OLD.publish_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ============================================================
-- 附：视图（5 个）/ 存储函数（4 个）/ 存储过程（3 个）
-- ============================================================

-- ============================================================
-- 一、存储函数（3 个）
-- ============================================================

DROP FUNCTION IF EXISTS fn_borrow_quota;
DROP FUNCTION IF EXISTS fn_overdue_days;
DROP FUNCTION IF EXISTS fn_fine_amount;
DROP FUNCTION IF EXISTS fn_credit_level;
DROP VIEW IF EXISTS v_reader_quota;
DROP VIEW IF EXISTS v_book_stock;
DROP VIEW IF EXISTS v_overdue_borrow;
DROP VIEW IF EXISTS v_borrow_detail;
DROP VIEW IF EXISTS v_borrow_rank;

DELIMITER $$

-- 1.1 信用分 -> 最大可借册数（>=90:5, 80-89:4, 60-79:3, <60:0）
CREATE FUNCTION fn_borrow_quota(p_credit INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN CASE
        WHEN p_credit >= 90 THEN 5
        WHEN p_credit >= 80 THEN 4
        WHEN p_credit >= 60 THEN 3
        ELSE 0
    END;
END$$

-- 1.2 信用分 -> 信用档位名称
CREATE FUNCTION fn_credit_level(p_credit INT)
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    RETURN CASE
        WHEN p_credit >= 90 THEN '优秀'
        WHEN p_credit >= 80 THEN '良好'
        WHEN p_credit >= 60 THEN '一般'
        ELSE '受限'
    END;
END$$

-- 1.3 逾期天数：按自然日相减；p_actual 为 NULL 表示尚未归还，取当前日期
CREATE FUNCTION fn_overdue_days(p_due DATETIME, p_actual DATETIME)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_actual DATE;
    IF p_due IS NULL THEN
        RETURN 0;
    END IF;
    SET v_actual = COALESCE(DATE(p_actual), CURDATE());
    RETURN GREATEST(DATEDIFF(v_actual, DATE(p_due)), 0);
END$$

-- 1.4 阶梯逾期罚金：1-7 天 0.20 元/天，8-14 天 0.50 元/天，15 天及以上 1.00 元/天
CREATE FUNCTION fn_fine_amount(p_days INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_days IS NULL OR p_days <= 0 THEN
        RETURN 0.00;
    END IF;
    RETURN ROUND(
        0.20 * LEAST(p_days, 7)
      + 0.50 * GREATEST(LEAST(p_days, 14) - 7, 0)
      + 1.00 * GREATEST(p_days - 14, 0), 2);
END$$

-- ============================================================
-- 二、存储过程（3 个）
-- ============================================================

DROP PROCEDURE IF EXISTS sp_register_reader;
DROP PROCEDURE IF EXISTS sp_borrow_book;
DROP PROCEDURE IF EXISTS sp_return_book;

-- 2.1 读者注册：卡号/手机号唯一校验 + 默认信用分 100、状态正常
CREATE PROCEDURE sp_register_reader(
    IN  p_card_no VARCHAR(20),
    IN  p_phone VARCHAR(11),
    IN  p_password VARCHAR(64),
    IN  p_name VARCHAR(50),
    IN  p_college VARCHAR(50),
    OUT p_reader_id INT,
    OUT p_msg VARCHAR(100)
)
sp_reg: BEGIN
    DECLARE v_cnt INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_reader_id = 0;
        SET p_msg = '注册失败：数据库异常';
    END;

    SET p_reader_id = 0;
    IF p_name IS NULL OR TRIM(p_name) = '' THEN
        SET p_msg = '注册失败：姓名不能为空';
        LEAVE sp_reg;
    END IF;
    IF p_card_no IS NULL OR p_card_no = '' OR p_phone IS NULL OR p_phone = '' THEN
        SET p_msg = '注册失败：卡号与手机号不能为空';
        LEAVE sp_reg;
    END IF;

    SELECT COUNT(*) INTO v_cnt FROM reader WHERE card_no = p_card_no;
    IF v_cnt > 0 THEN
        SET p_msg = CONCAT('注册失败：借阅卡号 ', p_card_no, ' 已存在');
        LEAVE sp_reg;
    END IF;

    SELECT COUNT(*) INTO v_cnt FROM reader WHERE phone = p_phone;
    IF v_cnt > 0 THEN
        SET p_msg = CONCAT('注册失败：手机号 ', p_phone, ' 已被占用');
        LEAVE sp_reg;
    END IF;

    INSERT INTO reader(card_no, phone, password, name, college, credit_score, status)
    VALUES (p_card_no, p_phone, p_password, p_name, p_college, 100, 1);

    SET p_reader_id = LAST_INSERT_ID();
    SET p_msg = CONCAT('注册成功：读者 ', p_reader_id, '（', p_name, '），初始信用分 100');
END$$

-- 2.2 借书：校验 -> 条件扣库存 -> 插借阅记录 -> 信用奖励（每日上限 20）同一事务
CREATE PROCEDURE sp_borrow_book(
    IN  p_reader_id INT,
    IN  p_book_id INT,
    OUT p_borrow_id INT,
    OUT p_msg VARCHAR(100)
)
sp_borrow: BEGIN
    DECLARE v_credit INT DEFAULT 0;
    DECLARE v_status TINYINT DEFAULT 0;
    DECLARE v_isbn VARCHAR(20);
    DECLARE v_title VARCHAR(200);
    DECLARE v_book_status TINYINT DEFAULT 0;
    DECLARE v_available INT DEFAULT 0;
    DECLARE v_active INT DEFAULT 0;
    DECLARE v_max INT DEFAULT 0;
    DECLARE v_cnt INT DEFAULT 0;
    DECLARE v_dup INT DEFAULT 0;
    DECLARE v_today_reward INT DEFAULT 0;
    DECLARE v_credit_after INT DEFAULT 0;
    DECLARE v_now DATETIME;
    DECLARE v_due DATETIME;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_borrow_id = 0;
        SET p_msg = '借阅失败：数据库异常，已回滚';
    END;

    SET p_borrow_id = 0;

    START TRANSACTION;

    -- 1. 读者校验
    SELECT COUNT(*) INTO v_cnt FROM reader WHERE reader_id = p_reader_id;
    IF v_cnt = 0 THEN
        SET p_msg = '借阅失败：读者不存在';
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;
    SELECT credit_score, status INTO v_credit, v_status FROM reader WHERE reader_id = p_reader_id;
    IF v_status = 2 THEN
        SET p_msg = '借阅失败：账号已注销，无法借阅';
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;
    IF v_status = 0 THEN
        SET p_msg = '借阅失败：账号处于停借状态，请联系管理员处理';
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;
    IF v_credit < 60 THEN
        SET p_msg = CONCAT('借阅失败：信用分 ', v_credit, ' 低于 60，暂停借阅');
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;

    -- 2. 可用额度 = 信用档位上限 - 当前未还册数
    SET v_max = fn_borrow_quota(v_credit);
    SELECT COUNT(*) INTO v_active FROM borrow_record WHERE reader_id = p_reader_id AND status IN (1, 3);
    IF v_active >= v_max THEN
        SET p_msg = CONCAT('借阅失败：信用档位（', fn_credit_level(v_credit), '）最多可借 ', v_max,
                           ' 本，当前已借 ', v_active, ' 本，请先归还');
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;

    -- 3. 图书校验
    SELECT COUNT(*) INTO v_cnt FROM book WHERE book_id = p_book_id;
    IF v_cnt = 0 THEN
        SET p_msg = '借阅失败：图书不存在';
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;
    SELECT isbn, title, status, available_count INTO v_isbn, v_title, v_book_status, v_available
      FROM book WHERE book_id = p_book_id;
    IF v_book_status <> 1 THEN
        SET p_msg = CONCAT('借阅失败：《', v_title, '》已下架，暂不可借阅');
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;
    IF v_available <= 0 THEN
        SET p_msg = CONCAT('借阅失败：《', v_title, '》当前可借数量为 0，可尝试预约');
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;

    -- 4. 本人是否已借同一 ISBN 且未还
    SELECT COUNT(*) INTO v_dup
      FROM borrow_record br JOIN book b ON b.book_id = br.book_id
     WHERE br.reader_id = p_reader_id AND b.isbn = v_isbn AND br.status IN (1, 3);
    IF v_dup > 0 THEN
        SET p_msg = CONCAT('借阅失败：您已借阅同一 ISBN（', v_isbn, '）且尚未归还');
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;

    -- 5. 条件扣减库存（并发下由 available_count > 0 保证不会超借）
    UPDATE book
       SET borrowed_count = borrowed_count + 1,
           available_count = available_count - 1
     WHERE book_id = p_book_id AND status = 1 AND available_count > 0;
    IF ROW_COUNT() = 0 THEN
        SET p_msg = '借阅失败：可借复本已被借走，请刷新后重试';
        ROLLBACK;
        LEAVE sp_borrow;
    END IF;

    -- 6. 插入借阅记录（借期 30 天）
    SET v_now = NOW();
    SET v_due = DATE_ADD(v_now, INTERVAL 30 DAY);
    INSERT INTO borrow_record(reader_id, book_id, borrow_date, due_date, renew_count, status)
    VALUES (p_reader_id, p_book_id, v_now, v_due, 0, 1);
    SET p_borrow_id = LAST_INSERT_ID();

    -- 7. 借阅信用奖励：成功借阅每册 +1，每日累计上限 20 分
    SELECT COALESCE(SUM(change_value), 0) INTO v_today_reward
      FROM credit_log
     WHERE reader_id = p_reader_id AND change_value > 0
       AND reason LIKE '借阅奖励%' AND create_time >= CURDATE();
    IF v_today_reward < 20 THEN
        UPDATE reader SET credit_score = credit_score + 1
         WHERE reader_id = p_reader_id AND status <> 2;
        SELECT credit_score INTO v_credit_after FROM reader WHERE reader_id = p_reader_id;
        INSERT INTO credit_log(reader_id, change_value, credit_after, reason, create_time)
        VALUES (p_reader_id, 1, v_credit_after, CONCAT('借阅奖励：图书 #', p_book_id), NOW());
    END IF;

    COMMIT;
    SET p_msg = CONCAT('借阅成功：《', v_title, '》，应还日期 ',
                       DATE_FORMAT(v_due, '%Y-%m-%d'), '，借阅记录 #', p_borrow_id);
END$$

-- 2.3 还书：回补库存（有等待预约则转预约保留并通知队首）-> 逾期阶梯罚金 -> 扣信用分
CREATE PROCEDURE sp_return_book(
    IN  p_borrow_id INT,
    IN  p_reader_id INT,
    OUT p_overdue_days INT,
    OUT p_fine DECIMAL(10,2),
    OUT p_msg VARCHAR(200)
)
sp_return: BEGIN
    DECLARE v_book_id INT DEFAULT 0;
    DECLARE v_rec_status TINYINT DEFAULT 0;
    DECLARE v_due DATETIME;
    DECLARE v_res_id INT DEFAULT 0;
    DECLARE v_cnt INT DEFAULT 0;
    DECLARE v_credit INT DEFAULT 0;
    DECLARE v_rstatus TINYINT DEFAULT 0;
    DECLARE v_title VARCHAR(200);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_overdue_days = 0;
        SET p_fine = 0.00;
        SET p_msg = '归还失败：数据库异常，已回滚';
    END;

    SET p_overdue_days = 0;
    SET p_fine = 0.00;

    START TRANSACTION;

    -- 1. 借阅记录校验（行锁防并发重复还书）
    SELECT COUNT(*) INTO v_cnt FROM borrow_record WHERE borrow_id = p_borrow_id AND reader_id = p_reader_id;
    IF v_cnt = 0 THEN
        SET p_msg = '归还失败：借阅记录不存在或不属于当前读者';
        ROLLBACK;
        LEAVE sp_return;
    END IF;
    SELECT book_id, status, due_date INTO v_book_id, v_rec_status, v_due
      FROM borrow_record WHERE borrow_id = p_borrow_id FOR UPDATE;
    IF v_rec_status NOT IN (1, 3) THEN
        SET p_msg = '归还失败：该借阅记录已归还，请勿重复操作';
        ROLLBACK;
        LEAVE sp_return;
    END IF;

    -- 2. 计算逾期天数与阶梯罚金
    SET p_overdue_days = fn_overdue_days(v_due, NOW());
    SET p_fine = fn_fine_amount(p_overdue_days);

    -- 3. 更新借阅记录为已还
    UPDATE borrow_record SET return_date = NOW(), status = 2
     WHERE borrow_id = p_borrow_id AND status IN (1, 3);

    -- 4. 查该书队首等待预约（status=1），无则返回 0
    SELECT COALESCE((SELECT reservation_id FROM reservation
                      WHERE book_id = v_book_id AND status = 1
                      ORDER BY reserve_time ASC, reservation_id ASC LIMIT 1), 0) INTO v_res_id;

    -- 5. 回补库存：有等待预约时该复本转「预约保留」，只减在借数、不增可借数
    IF v_res_id > 0 THEN
        UPDATE book SET borrowed_count = borrowed_count - 1
         WHERE book_id = v_book_id AND borrowed_count > 0;
        UPDATE reservation SET status = 2, notify_time = NOW()
         WHERE reservation_id = v_res_id AND status = 1;
    ELSE
        UPDATE book SET borrowed_count = borrowed_count - 1, available_count = available_count + 1
         WHERE book_id = v_book_id AND borrowed_count > 0;
    END IF;

    -- 6. 逾期生成罚金 + 扣 5 分信用分（低于 60 自动停借）
    IF p_fine > 0 THEN
        INSERT INTO fine(reader_id, borrow_id, amount, status, reason, create_time)
        VALUES (p_reader_id, p_borrow_id, p_fine, 1,
                CONCAT('逾期', p_overdue_days, '天：逾期1-7天0.2元/天，8-14天0.5元/天，15天及以上1元/天'),
                NOW());
        UPDATE reader SET credit_score = credit_score - 5
         WHERE reader_id = p_reader_id AND status <> 2;
        SELECT credit_score, status INTO v_credit, v_rstatus FROM reader WHERE reader_id = p_reader_id;
        IF v_credit < 60 AND v_rstatus = 1 THEN
            UPDATE reader SET status = 0 WHERE reader_id = p_reader_id AND status = 1;
        END IF;
        INSERT INTO credit_log(reader_id, change_value, credit_after, reason, create_time)
        VALUES (p_reader_id, -5, v_credit, CONCAT('罚金扣分：借阅记录 #', p_borrow_id), NOW());
    END IF;

    COMMIT;

    SET v_title = CONCAT('借阅记录 #', p_borrow_id, ' 归还成功');
    IF p_fine > 0 THEN
        SET v_title = CONCAT(v_title, '：逾期 ', p_overdue_days, ' 天，生成罚金 ', p_fine, ' 元，信用分扣 5 分');
    END IF;
    IF v_res_id > 0 THEN
        SET v_title = CONCAT(v_title, '；该复本已为队首预约（#', v_res_id, '）保留并通知');
    END IF;
    SET p_msg = v_title;
END$$

DELIMITER ;

-- ============================================================
-- 三、视图（5 个）
-- ============================================================
CREATE OR REPLACE VIEW v_reader_quota AS
SELECT r.reader_id,
       r.card_no,
       r.name,
       r.college,
       r.credit_score,
       r.status AS reader_status,
       fn_credit_level(r.credit_score) AS credit_level,
       fn_borrow_quota(r.credit_score) AS max_quota,
       COALESCE(br.active_cnt, 0) AS active_borrowed,
       GREATEST(fn_borrow_quota(r.credit_score) - COALESCE(br.active_cnt, 0), 0) AS available_quota,
       COALESCE(f.unpaid_cnt, 0) AS unpaid_fine_count
  FROM reader r
  LEFT JOIN (SELECT reader_id, COUNT(*) AS active_cnt
               FROM borrow_record WHERE status IN (1, 3)
              GROUP BY reader_id) br ON br.reader_id = r.reader_id
  LEFT JOIN (SELECT reader_id, COUNT(*) AS unpaid_cnt
               FROM fine WHERE status = 1
              GROUP BY reader_id) f ON f.reader_id = r.reader_id;

CREATE OR REPLACE VIEW v_book_stock AS
SELECT b.book_id,
       b.isbn,
       b.title,
       b.author,
       b.category,
       b.status,
       b.total_copies,
       b.borrowed_count,
       b.available_count,
       COALESCE(rsv.reserved_cnt, 0) AS reserved_copies,
       (b.total_copies - b.borrowed_count - b.available_count - COALESCE(rsv.reserved_cnt, 0)) AS stock_diff,
       CASE WHEN b.total_copies = b.borrowed_count + b.available_count + COALESCE(rsv.reserved_cnt, 0)
            THEN '一致' ELSE '不一致' END AS stock_check
  FROM book b
  LEFT JOIN (SELECT book_id, COUNT(*) AS reserved_cnt
               FROM reservation WHERE status = 2
              GROUP BY book_id) rsv ON rsv.book_id = b.book_id;

CREATE OR REPLACE VIEW v_overdue_borrow AS
SELECT br.borrow_id,
       br.reader_id,
       r.card_no,
       r.name AS reader_name,
       br.book_id,
       b.isbn,
       b.title,
       br.borrow_date,
       br.due_date,
       fn_overdue_days(br.due_date, NULL) AS overdue_days,
       fn_fine_amount(fn_overdue_days(br.due_date, NULL)) AS estimated_fine
  FROM borrow_record br
  JOIN reader r ON r.reader_id = br.reader_id
  JOIN book b ON b.book_id = br.book_id
 WHERE br.status = 3;

CREATE OR REPLACE VIEW v_borrow_detail AS
SELECT br.borrow_id,
       br.reader_id,
       r.card_no,
       r.name AS reader_name,
       br.book_id,
       b.isbn,
       b.title,
       b.category,
       br.borrow_date,
       br.due_date,
       br.return_date,
       br.renew_count,
       br.status,
       CASE br.status WHEN 1 THEN '借出' WHEN 2 THEN '已还' WHEN 3 THEN '逾期未还' ELSE '未知' END AS status_text,
       CASE WHEN br.status = 2 THEN fn_overdue_days(br.due_date, br.return_date)
            ELSE fn_overdue_days(br.due_date, NULL) END AS overdue_days
  FROM borrow_record br
  JOIN reader r ON r.reader_id = br.reader_id
  JOIN book b ON b.book_id = br.book_id;

CREATE OR REPLACE VIEW v_borrow_rank AS
SELECT b.book_id,
       b.isbn,
       b.title,
       b.category,
       COALESCE(br.borrow_count, 0) AS borrow_count,
       COALESCE(rv.avg_rating, 0) AS avg_rating,
       COALESCE(rv.review_count, 0) AS review_count
  FROM book b
  LEFT JOIN (SELECT book_id, COUNT(*) AS borrow_count
               FROM borrow_record GROUP BY book_id) br ON br.book_id = b.book_id
  LEFT JOIN (SELECT book_id, ROUND(AVG(rating), 2) AS avg_rating, COUNT(*) AS review_count
               FROM review GROUP BY book_id) rv ON rv.book_id = b.book_id;
