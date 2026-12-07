package com.gzlg.slms.service;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书业务接口（组员B：检索/详情）
 */
public interface BookService {

    /** 检索结果每页条数（课程要求：每页10条） */
    int PAGE_SIZE = 10;

    /**
     * 组合条件分页检索
     *
     * @param title         书名关键字，可为空
     * @param author        作者关键字，可为空
     * @param category      分类关键字，可为空
     * @param onlyAvailable 是否仅看可借
     * @param pageNo        请求页码（非法值自动纠偏）
     */
    PageBean<Book> search(String title, String author, String category,
                          boolean onlyAvailable, int pageNo);

    /**
     * 检索下拉框用的分类列表
     */
    List<String> listCategories();

    /**
     * 图书详情（不存在返回 null）
     */
    Book findById(int bookId);
}
