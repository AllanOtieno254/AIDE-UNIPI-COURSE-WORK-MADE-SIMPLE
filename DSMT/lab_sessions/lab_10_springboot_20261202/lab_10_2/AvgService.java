package it.unipi.dsmt.lab_10_2;

import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Service;

import jakarta.servlet.http.HttpSession;

import java.math.BigDecimal;
import java.math.RoundingMode;


@Service
public class AvgService {

    private BigDecimal total = BigDecimal.ZERO;
    private long count = 0;

    private static final String SESSION_TOTAL = "numberTotal";
    private static final String SESSION_COUNT = "numberCount";

    public synchronized Report add(BigDecimal number, HttpSession session) {
        BigDecimal sessionTotal = getSessionTotal(session).add(number);
        long sessionCount = getSessionCount(session) + 1;

        session.setAttribute(SESSION_TOTAL, sessionTotal);
        session.setAttribute(SESSION_COUNT, sessionCount);
        total = total.add(number);
        count++;

        return new Report(computeSummary(total, count),
                computeSummary(sessionTotal, sessionCount));
    }

    public synchronized Report reportAvg(HttpSession session) {
        return new Report(computeSummary(total, count),
                computeSummary(getSessionTotal(session), getSessionCount(session)));
    }

    private BigDecimal getSessionTotal(HttpSession session) {
        BigDecimal sessionTotal = (BigDecimal) session.getAttribute(SESSION_TOTAL);
        return sessionTotal == null ? BigDecimal.ZERO : sessionTotal;
    }

    private long getSessionCount(HttpSession session) {
        Long sessionCount = (Long) session.getAttribute(SESSION_COUNT);
        return sessionCount == null ? 0 : sessionCount;
    }

    private Summary computeSummary(BigDecimal total, long count) {
        if (count == 0) {
            return new Summary(0, null);
        }

        BigDecimal average = total.divide(
                BigDecimal.valueOf(count), 2, RoundingMode.HALF_UP);

        return new Summary(count, average);
    }

    public record Report(Summary global, Summary session) {}

    public record Summary(long count, BigDecimal average) {}
}

