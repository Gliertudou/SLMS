package com.gzlg.slms.dao;

import com.gzlg.slms.entity.FineAppeal;

import java.util.List;

/**
 * 罚金申诉数据访问接口
 */
public interface FineAppealDao {

    /**
     * 插入一条申诉记录
     *
     * @return 新增的申诉ID（0 表示失败）
     */
    int insert(FineAppeal appeal);

    /**
     * 查询读者本人全部申诉（关联罚金信息），按提交时间倒序
     */
    List<FineAppeal> findByReader(int readerId);

    /**
     * 按申诉ID查询（含关联罚金与读者信息）
     */
    FineAppeal findById(int appealId);

    /**
     * 管理员：查询全部申诉（可按状态筛选，null 表示全部）
     */
    List<FineAppeal> findAll(Integer status);

    /**
     * 处理申诉：更新状态、处理意见与处理时间
     *
     * @return 受影响行数（0 表示不存在/已处理）
     */
    int handle(int appealId, int status, String handleNote);

    /**
     * 统计某条罚金是否存在待处理的申诉
     */
    boolean existsPending(int fineId, int readerId);
}
