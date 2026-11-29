package com.logifleet.maintenance.controller;

import com.logifleet.maintenance.entity.Maintenance;
import com.logifleet.maintenance.repository.MaintenanceRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/maintenance")
public class MaintenanceController {

    private final MaintenanceRepository repository;

    public MaintenanceController(MaintenanceRepository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<Maintenance> getAllMaintenance() {
        return repository.findAll();
    }

    @GetMapping("/{id}")
    public Maintenance getMaintenance(@PathVariable Long id) {
        return repository.findById(id).orElse(null);
    }

    @PostMapping
    public Maintenance addMaintenance(@RequestBody Maintenance maintenance) {
        return repository.save(maintenance);
    }

    @PutMapping("/{id}")
    public Maintenance updateMaintenance(
            @PathVariable Long id,
            @RequestBody Maintenance maintenance) {

        maintenance.setId(id);
        return repository.save(maintenance);
    }

    @DeleteMapping("/{id}")
    public void deleteMaintenance(@PathVariable Long id) {
        repository.deleteById(id);
    }
}