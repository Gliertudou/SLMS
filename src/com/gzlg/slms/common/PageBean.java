package com.gzlg.slms.common;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * 通用分页封装：当前页数据 + 页码信息
 * JSP 中通过 EL 直接取值，如 ${pageBean.list}、${pageBean.hasPrev}
 */
public class PageBean<T> implements Serializable {
    private static final long serialVersionUID = 1L;

    /** 页码条最多显示的页码个数 */
    private static final int PAGE_WINDOW = 5;

    private final int pageNo;      // 当前页码（从1开始，已纠偏）
    private final int pageSize;    // 每页条数
    private final int totalCount;  // 总记录数
    private final int totalPages;  // 总页数
    private final List<T> list;    // 当前页数据

    private final int startPage;   // 页码条起始页
    private final int endPage;     // 页码条结束页

    public PageBean(int pageNo, int pageSize, int totalCount, List<T> list) {
        this.pageSize = pageSize <= 0 ? 10 : pageSize;
        this.totalCount = Math.max(totalCount, 0);
        this.totalPages = (this.totalCount + this.pageSize - 1) / this.pageSize;
        this.pageNo = normalizePageNo(pageNo, this.pageSize, this.totalCount);
        this.list = list == null ? new ArrayList<T>() : list;

        int start = this.pageNo - PAGE_WINDOW / 2;
        if (start < 1) {
            start = 1;
        }
        int end = start + PAGE_WINDOW - 1;
        if (end > this.totalPages) {
            end = this.totalPages;
            start = Math.max(1, end - PAGE_WINDOW + 1);
        }
        this.startPage = this.totalPages == 0 ? 1 : start;
        this.endPage = end;
    }

    /**
     * 页码纠偏：小于1归1，超过总页数归最后一页，无数据时归1
     * Service 在查询前调用，保证 SQL 的 OFFSET 与 PageBean 显示一致
     */
    public static int normalizePageNo(int pageNo, int pageSize, int totalCount) {
        int size = pageSize <= 0 ? 10 : pageSize;
        int count = Math.max(totalCount, 0);
        int pages = (count + size - 1) / size;
        if (pages == 0 || pageNo < 1) {
            return 1;
        }
        return Math.min(pageNo, pages);
    }

    public int getPageNo() {
        return pageNo;
    }

    public int getPageSize() {
        return pageSize;
    }

    public int getTotalCount() {
        return totalCount;
    }

    public int getTotalPages() {
        return totalPages;
    }

    public List<T> getList() {
        return Collections.unmodifiableList(list);
    }

    public int getStartPage() {
        return startPage;
    }

    public int getEndPage() {
        return endPage;
    }

    public boolean isHasPrev() {
        return pageNo > 1;
    }

    public boolean isHasNext() {
        return pageNo < totalPages;
    }

    public int getPrevPage() {
        return isHasPrev() ? pageNo - 1 : 1;
    }

    public int getNextPage() {
        return isHasNext() ? pageNo + 1 : totalPages;
    }
}
