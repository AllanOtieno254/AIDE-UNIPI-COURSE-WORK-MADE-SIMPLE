package it.unipi.dsmt.lab_10;

import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;


@Service
public class AvgService {

    private BigDecimal total = BigDecimal.ZERO;
    private long count = 0;

    public synchronized Summary add(BigDecimal n) {
        total = total.add(n);
        count++;
        return computeSummary();
    }

    public synchronized Summary reportAvg() {
        return computeSummary();
    }

    private Summary computeSummary() {
        if (count == 0) {
            return new Summary(0, null);
        }

        BigDecimal average = total.divide(
                BigDecimal.valueOf(count), 2, RoundingMode.HALF_UP);

        return new Summary(count, average);
    }

    public record Summary(long count, BigDecimal average) {}
}
