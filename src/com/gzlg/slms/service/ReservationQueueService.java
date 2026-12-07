package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reservation;

import java.util.List;

/**
 * 预约队列业务接口（组员C，后台预约队列管理）
 */
public interface ReservationQueueService {

    /**
     * 按 ISBN 查询等待中的预约队列
     */
    List<Reservation> getQueue(String isbn);

    /**
     * 标记到书通知
     */
    Result notify(int reservationId);
}
