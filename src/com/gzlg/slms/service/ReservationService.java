package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reservation;

import java.util.List;

/**
 * 读者端预约业务接口（组员D）
 */
public interface ReservationService {

    /**
     * 预约图书：仅当该书可借数量为 0 时允许；同一读者同一 ISBN 同时仅 1 条有效预约。
     *
     * @return 成功时 msg 含「前面还有几人」提示，data 为新预约记录
     */
    Result reserve(int readerId, int bookId);

    /**
     * 读者本人的全部预约（含排队位置 waitingAhead，仅本人数据）
     */
    List<Reservation> myReservations(int readerId);

    /**
     * 取消本人一条「等待中」的预约（status 1→3），仅本人可取消。
     * 取消后排队序号由实时计算自动前移，无需额外重排。
     */
    Result cancel(int readerId, int reservationId);
}
