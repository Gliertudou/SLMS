package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Reservation;

import java.util.List;

/**
 * 预约队列数据访问接口（组员C，后台预约队列管理）
 * 与组员D的 ReservationService（读者端预约创建/取消）职责分离，避免类名冲突。
 */
public interface ReservationQueueDao {

    /**
     * 按 ISBN 查询等待中的预约队列（status=1），按预约时间升序
     */
    List<Reservation> findQueueByIsbn(String isbn);

    /**
     * 按预约ID查询（含关联读者姓名/书名/ISBN）
     */
    Reservation findById(int reservationId);

    /**
     * 标记到书通知：status 1→2，写入 notify_time
     *
     * @return 受影响行数（0 表示记录不存在或已非等待状态）
     */
    int markNotified(int reservationId);
}
