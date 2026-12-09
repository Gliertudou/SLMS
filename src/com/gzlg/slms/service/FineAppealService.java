package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.FineAppeal;

import java.util.List;

/**
 * 罚金申诉业务接口
 */
public interface FineAppealService {

    /**
     * 读者提交申诉（须为本人、罚金未缴、且无待处理申诉）
     */
    Result submit(int readerId, int fineId, String reason);

    /**
     * 读者本人全部申诉记录
     */
    List<FineAppeal> myAppeals(int readerId);

    /**
     * 管理员：查询全部申诉（可按状态筛选，null 表示全部）
     */
    List<FineAppeal> listAll(Integer status);

    /**
     * 管理员：处理申诉（approve=true 通过并免除罚金；false 驳回）
     */
    Result handle(int appealId, boolean approve, String note);
}
