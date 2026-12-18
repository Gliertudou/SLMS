package com.gzlg.slms.dao.impl;

import com.gzlg.slms.common.BorrowRank;
import com.gzlg.slms.common.DailyStat;
import com.gzlg.slms.common.OverdueItem;
import com.gzlg.slms.common.Overview;
import com.gzlg.slms.dao.StatisticsDao;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 统计报表数据访问实现（JDBC + PreparedStatement）
 */
public class StatisticsDaoImpl implements StatisticsDao {

    // 借阅排行：按图书分组统计借阅次数，降序取前 limit 条
    @Override
    public List<BorrowRank> topBorrowed(int limit) {
        String sql = "SELECT b.title, b.isbn, COUNT(br.borrow_id) AS borrow_count "
                + "FROM borrow_record br JOIN book b ON br.book_id = b.book_id "
                + "WHERE b.status <> 2 "
                + "GROUP BY b.book_id, b.title, b.isbn "
                + "ORDER BY borrow_count DESC, b.book_id ASC LIMIT ?";
        List<BorrowRank> list = new ArrayList<BorrowRank>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BorrowRank r = new BorrowRank();
                    r.setTitle(rs.getString("title"));
                    r.setIsbn(rs.getString("isbn"));
                    r.setBorrowCount(rs.getInt("borrow_count"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 逾期清单：status=3 的记录按应还日期升序，计算逾期天数
    @Override
    public List<OverdueItem> overdueList() {
        String sql = "SELECT b.title AS book_title, b.isbn AS isbn, r.name AS reader_name, br.due_date, "
                + "DATEDIFF(CURDATE(), DATE(br.due_date)) AS overdue_days "
                + "FROM borrow_record br "
                + "JOIN book b ON br.book_id = b.book_id "
                + "JOIN reader r ON br.reader_id = r.reader_id "
                + "WHERE br.status = 3 ORDER BY br.due_date ASC";
        List<OverdueItem> list = new ArrayList<OverdueItem>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                OverdueItem item = new OverdueItem();
                item.setBookTitle(rs.getString("book_title"));
                item.setIsbn(rs.getString("isbn"));
                item.setReaderName(rs.getString("reader_name"));
                item.setDueDate(rs.getTimestamp("due_date"));
                item.setOverdueDays(rs.getInt("overdue_days"));
                list.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 按日统计借出量与归还量（UNION ALL 合并后 GROUP BY 日期）
    @Override
    public List<DailyStat> dailyBorrowReturn() {
        String sql = "SELECT d, SUM(is_borrow) AS borrow_count, SUM(is_return) AS return_count FROM ( "
                + "SELECT DATE(borrow_date) AS d, 1 AS is_borrow, 0 AS is_return FROM borrow_record "
                + "UNION ALL "
                + "SELECT DATE(return_date) AS d, 0 AS is_borrow, 1 AS is_return FROM borrow_record "
                + "WHERE return_date IS NOT NULL "
                + ") t GROUP BY d ORDER BY d ASC";
        List<DailyStat> list = new ArrayList<DailyStat>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                DailyStat s = new DailyStat();
                s.setDate(rs.getString("d"));
                s.setBorrowCount(rs.getInt("borrow_count"));
                s.setReturnCount(rs.getInt("return_count"));
                list.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 图书藏量对比：按总册数降序查询全部图书（排除逻辑删除 status=2 的图书）
    @Override
    public List<Book> stockCompare() {
        String sql = "SELECT * FROM book WHERE status <> 2 ORDER BY total_copies DESC, book_id ASC";
        List<Book> list = new ArrayList<Book>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapBook(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 首页数据概览：一条 SQL 聚合在架图书、读者、在借、预约、未缴罚金五项指标
    @Override
    public Overview overview() {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM book WHERE status = 1) AS book_count, "
                + "(SELECT COUNT(*) FROM reader WHERE status = 1) AS reader_count, "
                + "(SELECT COUNT(*) FROM borrow_record WHERE status IN (1,3)) AS borrow_count, "
                + "(SELECT COUNT(*) FROM reservation WHERE status IN (1,2)) AS reservation_count, "
                + "(SELECT COUNT(*) FROM fine WHERE status = 1) AS fine_count";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                Overview o = new Overview();
                o.setBookCount(rs.getInt("book_count"));
                o.setReaderCount(rs.getInt("reader_count"));
                o.setBorrowCount(rs.getInt("borrow_count"));
                o.setReservationCount(rs.getInt("reservation_count"));
                o.setUnpaidFineCount(rs.getInt("fine_count"));
                return o;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return new Overview();
    }

    // 将 book 表结果集映射为 Book 实体
    private Book mapBook(ResultSet rs) throws SQLException {
        Book b = new Book();
        b.setBookId(rs.getInt("book_id"));
        b.setIsbn(rs.getString("isbn"));
        b.setTitle(rs.getString("title"));
        b.setAuthor(rs.getString("author"));
        b.setPublisher(rs.getString("publisher"));
        b.setCategory(rs.getString("category"));
        b.setPublishDate(rs.getDate("publish_date"));
        b.setTotalCopies(rs.getInt("total_copies"));
        b.setBorrowedCount(rs.getInt("borrowed_count"));
        b.setAvailableCount(rs.getInt("available_count"));
        b.setCover(rs.getString("cover"));
        b.setStatus(rs.getInt("status"));
        b.setCreateTime(rs.getTimestamp("create_time"));
        return b;
    }
}
