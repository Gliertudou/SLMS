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

