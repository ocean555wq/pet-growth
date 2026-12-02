package app.petgrowth.records;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class RecordsController {
    private final PetService pets;
    private final DiaryService diaries;
    private final RecognizeSettings recognizeSettings;

    public RecordsController(PetService pets, DiaryService diaries, RecognizeSettings recognizeSettings) {
        this.pets = pets;
        this.diaries = diaries;
        this.recognizeSettings = recognizeSettings;
    }

    @GetMapping("/pets")
    public ResponseEntity<Map<String, Object>> pets(@RequestAttribute("actor") Actor actor) {
        return Api.ok(pets.list(actor.requireFamily()));
    }

    @PostMapping("/pets")
    public ResponseEntity<Map<String, Object>> createPet(
            @RequestAttribute("actor") Actor actor, @RequestBody Map<String, Object> body) {
        return Api.created(pets.create(actor, body));
    }

    @GetMapping("/pets/{petId}")
    public ResponseEntity<Map<String, Object>> pet(
            @RequestAttribute("actor") Actor actor, @PathVariable long petId) {
        return Api.ok(pets.detail(actor.requireFamily(), petId));
    }

    @PatchMapping("/pets/{petId}")
    public ResponseEntity<Map<String, Object>> editPet(
            @RequestAttribute("actor") Actor actor, @PathVariable long petId,
            @RequestBody Map<String, Object> body) {
        return Api.ok(pets.edit(actor, petId, body));
    }

    @GetMapping("/pets/{petId}/diaries")
    public ResponseEntity<Map<String, Object>> diaries(
            @RequestAttribute("actor") Actor actor, @PathVariable long petId,
            @RequestParam(required = false) Integer page, @RequestParam(required = false) Integer size,
            @RequestParam(required = false) String sort) {
        return Api.ok(diaries.list(actor.requireFamily(), petId, page, size, sort));
    }

    @PostMapping("/diaries")
    public ResponseEntity<Map<String, Object>> createDiary(
            @RequestAttribute("actor") Actor actor, @RequestBody Map<String, Object> body) {
        return Api.created(diaries.create(actor, body));
    }

    @GetMapping("/diaries/{diaryId}")
    public ResponseEntity<Map<String, Object>> diary(
            @RequestAttribute("actor") Actor actor, @PathVariable long diaryId) {
        return Api.ok(diaries.detail(actor.requireFamily(), diaryId));
    }

    @PatchMapping("/diaries/{diaryId}")
    public ResponseEntity<Map<String, Object>> editDiary(
            @RequestAttribute("actor") Actor actor, @PathVariable long diaryId,
            @RequestBody Map<String, Object> body) {
        return Api.ok(diaries.edit(actor, diaryId, body));
    }

    @DeleteMapping("/diaries/{diaryId}")
    public ResponseEntity<Map<String, Object>> deleteDiary(
            @RequestAttribute("actor") Actor actor, @PathVariable long diaryId) {
        diaries.delete(actor, diaryId);
        return Api.noContent();
    }

    @GetMapping("/config/recognize")
    public ResponseEntity<Map<String, Object>> recognize(@RequestAttribute("actor") Actor actor) {
        return Api.ok(recognizeSettings.payload());
    }
}
