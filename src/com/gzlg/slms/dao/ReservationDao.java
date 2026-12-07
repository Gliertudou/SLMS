package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Reservation;

import java.util.List;

/**
 * 读者端预约数据访问接口（组员D：预约创建/排队位置查询）
 * 与组员C的后台预约队列 ReservationQueueDao 职责分离，互不依赖。
 */
public interface ReservationDao {

    /**
     * 查询读者对某书的有效预约（status=1等待 / 2已通知），无则 null
     */
    Reservation findActiveByReaderAndBook(int readerId, int bookId);

    /**
     * 新增预约（status=1 等待），返回自增主键 reservation_id；0 表示失败
     */
    int insert(Reservation reservation);

    /**
     * 查询读者本人的全部预约（关联书名/ISBN），按预约时间倒序
     */
    List<Reservation> findByReader(int readerId);

    /**
     * 计算某条预约在等待队列中「前面还有几人」
     * 仅统计同书、status=1 且预约时间早于（或相同时主键更小）的等待记录
     */
    int countWaitingAhead(int reservationId);

    /**
     * 按预约ID查询（含关联书名/ISBN），用于取消前校验归属
     */
    Reservation findById(int reservationId);

    /**
     * 取消等待中的预约：status 1→3（带 reader_id 归属校验，防越权取消）
     *
     * @return 受影响行数（0 表示不存在/非本人/已非等待状态）
     */
    int cancelWaiting(int reservationId, int readerId);
}
