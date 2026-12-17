package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.ReservationDao;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 读者端预约数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class ReservationDaoImpl implements ReservationDao {

    private static final String BASE_SELECT =
            "SELECT rv.reservation_id, rv.reader_id, rv.book_id, rv.reserve_time, rv.status, rv.notify_time, "
                    + "b.title AS book_title, b.isbn AS isbn "
                    + "FROM reservation rv JOIN book b ON rv.book_id = b.book_id ";

    // 查询读者对某图书的有效预约（status 1 等待 / 2 已通知），防重复预约
    @Override
    public Reservation findActiveByReaderAndBook(int readerId, int bookId) {
        String sql = BASE_SELECT + "WHERE rv.reader_id = ? AND rv.book_id = ? AND rv.status IN (1, 2) "
                + "ORDER BY rv.reserve_time ASC, rv.reservation_id ASC LIMIT 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
            ps.setInt(2, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 新增预约记录（status=1 等待中），返回自增 reservation_id
    @Override
    public int insert(Reservation reservation) {
        String sql = "INSERT INTO reservation(reader_id, book_id, reserve_time, status) VALUES(?, ?, NOW(), 1)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, reservation.getReaderId());
            ps.setInt(2, reservation.getBookId());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 查询读者的全部预约（关联 book 取书名/ISBN）
    @Override
    public List<Reservation> findByReader(int readerId) {
        String sql = BASE_SELECT + "WHERE rv.reader_id = ? ORDER BY rv.reserve_time DESC, rv.reservation_id DESC";
        List<Reservation> list = new ArrayList<Reservation>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 计算当前预约前面还有多少人排队（同书、status=1、更早的预约）
    @Override
    public int countWaitingAhead(int reservationId) {
        // 自连接：b 为当前预约，a 为同书等待队列中排在其之前的记录
        String sql = "SELECT COUNT(*) FROM reservation a "
                + "JOIN reservation b ON b.reservation_id = ? "
                + "WHERE a.book_id = b.book_id AND a.status = 1 "
                + "AND (a.reserve_time < b.reserve_time "
                + "OR (a.reserve_time = b.reserve_time AND a.reservation_id < b.reservation_id))";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reservationId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 按 reservation_id 查询预约详情
    @Override
    public Reservation findById(int reservationId) {
        String sql = BASE_SELECT + "WHERE rv.reservation_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reservationId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 读者取消等待中的预约（仅本人且 status=1 可取消，置为 3 已取消）
    @Override
    public int cancelWaiting(int reservationId, int readerId) {
        String sql = "UPDATE reservation SET status = 3 "
                + "WHERE reservation_id = ? AND reader_id = ? AND status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reservationId);
            ps.setInt(2, readerId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 将 reservation 关联查询结果映射为 Reservation 实体
    private Reservation mapRow(ResultSet rs) throws SQLException {
        Reservation rv = new Reservation();
        rv.setReservationId(rs.getInt("reservation_id"));
        rv.setReaderId(rs.getInt("reader_id"));
        rv.setBookId(rs.getInt("book_id"));
        rv.setReserveTime(rs.getTimestamp("reserve_time"));
        rv.setStatus(rs.getInt("status"));
        rv.setNotifyTime(rs.getTimestamp("notify_time"));
        rv.setBookTitle(rs.getString("book_title"));
        rv.setIsbn(rs.getString("isbn"));
        return rv;
    }
}
