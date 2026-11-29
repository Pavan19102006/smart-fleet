package com.logifleet.trip.controller;

import com.logifleet.trip.entity.Trip;
import com.logifleet.trip.repository.TripRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/trips")
public class TripController {

    private final TripRepository repository;

    public TripController(TripRepository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<Trip> getAllTrips() {
        return repository.findAll();
    }

    @GetMapping("/{id}")
    public Trip getTrip(@PathVariable Long id) {
        return repository.findById(id).orElse(null);
    }

    @PostMapping
    public Trip addTrip(@RequestBody Trip trip) {
        return repository.save(trip);
    }

    @PutMapping("/{id}")
    public Trip updateTrip(@PathVariable Long id,
                           @RequestBody Trip trip) {
        trip.setId(id);
        return repository.save(trip);
    }

    @DeleteMapping("/{id}")
    public void deleteTrip(@PathVariable Long id) {
        repository.deleteById(id);
    }
}