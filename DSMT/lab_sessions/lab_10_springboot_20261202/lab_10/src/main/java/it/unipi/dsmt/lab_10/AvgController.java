package it.unipi.dsmt.lab_10;

import java.math.BigDecimal;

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
    public String showPage(Model model) {
        return showSummary(service.reportAvg(), model);
    }

    @PostMapping("/numbers")
    public String receiveNumber(@RequestParam("number") BigDecimal number,
                               Model model) {
        return showSummary(service.add(number), model);
    }

    private String showSummary(AvgService.Summary result, Model model) {
        model.addAttribute("count", result.count());
        model.addAttribute("average", result.average());
        return "average";
    }
}
