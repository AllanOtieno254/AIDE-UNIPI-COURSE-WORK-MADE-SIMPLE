package it.unipi.dsmt.lab_10_2;

import java.math.BigDecimal;

import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class AvgController {

    private final AvgService service;

    public AvgController(AvgService service) {
        this.service = service;
    }

    @GetMapping("/")
    public String showPage(HttpSession session, Model model) {
        return showSummary(service.reportAvg(session), model);
    }

    @PostMapping("/numbers")
    public String receiveNumber(@RequestParam("number") BigDecimal number,
                                HttpSession session, Model model) {
        return showSummary(service.add(number, session), model);
    }

    private String showSummary(AvgService.Report result, Model model) {
        model.addAttribute("count", result.global().count());
        model.addAttribute("average", result.global().average());
        model.addAttribute("sessionCount", result.session().count());
        model.addAttribute("sessionAverage", result.session().average());
        return "average";
    }
}

