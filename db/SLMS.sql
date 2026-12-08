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

-- ================= 测试数据 =================
-- 管理员（密码 SHA-256：admin）
INSERT INTO admin (admin_id, username, password, real_name, role, status) VALUES
(1, 'admin',   '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '系统管理员', 1, 1),
(2, 'manager', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '普通管理员', 2, 1);

-- 读者（密码 SHA-256：abc123）
INSERT INTO reader (reader_id, card_no, phone, password, name, gender, email, college, credit_score, status) VALUES
(1, 'R10001', '13800000001', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '张三', '男', 'zhangsan@example.com', '计算机学院',   100, 1),
(2, 'R10002', '13800000002', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '李四', '女', 'lisi@example.com',      '外国语学院',   80, 1),
(3, 'R10003', '13800000003', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '王五', '男', 'wangwu@example.com',   '计算机学院',   100, 0),
(4, 'R10004', '13800000004', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '赵六', '女', 'zhaoliu@example.com', '外国语学院',   100, 1),
(5, 'R10005', '13800000005', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '孙七', '男', 'sunqi@example.com',   '经济管理学院', 100, 1);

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

-- ============================================================
-- 完整功能测试账户
-- 读者：13900000006 / abc123（姓名：测试读者，信用分 90，可借上限 5 本）
-- 覆盖：借阅、续借、还书、逾期罚金自动生成、预约排队、取消预约、
--       预约取书、罚金扫码缴纳、信用分流水、星级评分与评论
-- ============================================================
INSERT INTO reader (reader_id, card_no, phone, password, name, gender, email, college, credit_score, status) VALUES
(6, 'R10006', '13900000006', '6ca13d52ca70c883e0f0bb101e425a89e8624de51db2d2392593af6a84118090', '测试读者', '男', 'test@example.com', '计算机学院', 90, 1);

-- 图书库存调整（仅调整被测图书，保持库存约束一致）
UPDATE book SET borrowed_count = 1, available_count = 0 WHERE book_id = 8;  -- 1 册在借 + 1 册预约保留（预约取书场景）
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 9;  -- 1 册在借（续借场景）
UPDATE book SET borrowed_count = 1, available_count = 2 WHERE book_id = 10; -- 1 册逾期未还（还书生成罚金场景）

-- 借阅记录
INSERT INTO borrow_record (borrow_id, reader_id, book_id, borrow_date, due_date, return_date, renew_count, status) VALUES
(11, 2, 8,  '2026-11-01 10:00:00', '2026-12-01 10:00:00', NULL, 0, 1),   -- 他人借出，另一复本已预约保留
(12, 6, 9,  '2026-11-25 10:00:00', '2026-12-25 10:00:00', NULL, 0, 1),   -- 未逾期，可续借
(13, 6, 10, '2026-10-01 10:00:00', '2026-10-31 10:00:00', NULL, 0, 3),   -- 逾期未还，还书自动生成罚金
(14, 6, 11, '2026-09-01 10:00:00', '2026-10-01 10:00:00', '2026-09-20 10:00:00', 0, 2); -- 已归还历史

-- 预约：1 条等待中（可取消），1 条已通知（可取书）
INSERT INTO reservation (reservation_id, reader_id, book_id, reserve_time, status, notify_time) VALUES
(3, 6, 2, '2026-12-03 10:00:00', 1, NULL),
(4, 6, 8, '2026-11-28 10:00:00', 2, '2026-11-30 09:00:00');

-- 罚金：1 条未缴（可扫码支付），1 条已缴
INSERT INTO fine (fine_id, reader_id, borrow_id, amount, status, reason, create_time, pay_time) VALUES
(2, 6, 14, 3.00, 1, '逾期归还罚金', '2026-09-21 10:00:00', NULL),
(3, 6, 14, 2.00, 2, '逾期归还罚金', '2026-09-21 10:00:00', '2026-09-21 12:00:00');

-- 信用流水（初始 100，逾期扣 10，当前 90）
INSERT INTO credit_log (log_id, reader_id, change_value, credit_after, reason, create_time) VALUES
(7, 6, 100, 100, '注册初始信用分', '2026-09-01 09:00:00'),
(8, 6, -10, 90,  '逾期归还扣分',   '2026-09-21 10:00:00');

-- 评分评论（可测试重复提交更新评价）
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

-- ============================================================
-- 003_add_notice.sql
-- 新增公告表 notice，用于平台首页「图书管理规则公告」板块
-- 含 6 条种子数据（入馆须知 / 借阅规则 / 续借预约 / 违章处理 / 赔偿办法 / 信用管理）
-- ============================================================

CREATE TABLE IF NOT EXISTS notice (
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
 '信用分满分100，逾期、违章扣分，按时归还奖励。',
 '一、读者初始信用分为100分。\n二、逾期归还每次扣10分，图书遗失、损坏赔偿后扣20分，其他违章视情节扣分。\n三、信用分90分及以上可借5本，80—89分可借4本，60—79分可借3本，低于60分暂停借阅。\n四、信用分可通过按时归还、参加图书馆活动等方式恢复。\n五、信用分变动全程记录于信用流水，读者可在个人中心查询。',
 '2026-05-19 15:50:00');
