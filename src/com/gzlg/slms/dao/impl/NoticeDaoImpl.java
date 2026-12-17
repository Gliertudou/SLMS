package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.NoticeDao;
import com.gzlg.slms.entity.Notice;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 图书馆管理规则公告数据访问实现（JDBC + PreparedStatement）
 */
public class NoticeDaoImpl implements NoticeDao {

    // 查询全部公告，按发布时间倒序
    @Override
    public List<Notice> listAll() {
        String sql = "SELECT notice_id, title, category, summary, content, publish_time "
                + "FROM notice ORDER BY publish_time DESC, notice_id DESC";
        List<Notice> list = new ArrayList<Notice>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 按 notice_id 查询公告详情
    @Override
    public Notice findById(int noticeId) {
        String sql = "SELECT notice_id, title, category, summary, content, publish_time "
                + "FROM notice WHERE notice_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, noticeId);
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

    // 将 notice 表结果集映射为 Notice 实体
    private Notice mapRow(ResultSet rs) throws SQLException {
        Notice n = new Notice();
        n.setNoticeId(rs.getInt("notice_id"));
        n.setTitle(rs.getString("title"));
        n.setCategory(rs.getString("category"));
        n.setSummary(rs.getString("summary"));
        n.setContent(rs.getString("content"));
        n.setPublishTime(rs.getTimestamp("publish_time"));
        return n;
    }
}
