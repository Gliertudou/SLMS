package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.ReservationQueueDao;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 预约队列数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class ReservationQueueDaoImpl implements ReservationQueueDao {

    private static final String JOIN_SELECT =
            "SELECT rv.reservation_id, rv.reader_id, rv.book_id, rv.reserve_time, rv.status, rv.notify_time, "
                    + "b.title AS book_title, b.isbn AS isbn, r.name AS reader_name "
                    + "FROM reservation rv "
                    + "JOIN book b ON rv.book_id = b.book_id "
                    + "JOIN reader r ON rv.reader_id = r.reader_id ";

    // 后台按 ISBN 查询等待队列（status=1），按预约时间升序
    @Override
    public List<Reservation> findQueueByIsbn(String isbn) {
        String sql = JOIN_SELECT + "WHERE b.isbn = ? AND rv.status = 1 ORDER BY rv.reserve_time ASC";
        List<Reservation> list = new ArrayList<Reservation>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, isbn);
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

    // 按预约 ID 查询队列记录（关联 book/reader）
    @Override
    public Reservation findById(int reservationId) {
        String sql = JOIN_SELECT + "WHERE rv.reservation_id = ?";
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

    // 标记预约为已通知（status 1→2）并记录通知时间
    @Override
    public int markNotified(int reservationId) {
        String sql = "UPDATE reservation SET status = 2, notify_time = NOW() "
                + "WHERE reservation_id = ? AND status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reservationId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 将预约队列关联查询结果映射为 Reservation 实体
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
        rv.setReaderName(rs.getString("reader_name"));
        return rv;
    }
}
