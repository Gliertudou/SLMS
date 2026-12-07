package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.ReservationQueueDao;
import com.gzlg.slms.dao.impl.ReservationQueueDaoImpl;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.service.ReservationQueueService;

import java.util.ArrayList;
import java.util.List;

/**
 * 预约队列业务实现
 */
public class ReservationQueueServiceImpl implements ReservationQueueService {

    private final ReservationQueueDao queueDao = new ReservationQueueDaoImpl();

    @Override
    public List<Reservation> getQueue(String isbn) {
        if (isbn == null || isbn.trim().isEmpty()) {
            return new ArrayList<Reservation>();
        }
        return queueDao.findQueueByIsbn(isbn.trim());
    }

    @Override
    public Result notify(int reservationId) {
        if (reservationId <= 0) {
            return Result.fail("预约ID无效");
        }
        Reservation rv = queueDao.findById(reservationId);
        if (rv == null) {
            return Result.fail("预约记录不存在");
        }
        if (rv.getStatus() != 1) {
            return Result.fail("该预约已处理（非等待状态）");
        }
        if (queueDao.markNotified(reservationId) <= 0) {
            return Result.fail("标记到书通知失败");
        }
        return Result.ok();
    }
}
