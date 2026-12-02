package app.petgrowth.media;

import app.petgrowth.common.Actor;
import app.petgrowth.common.Api;
import org.springframework.http.MediaType;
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
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/v1")
class PhotoController {
    private final PhotoService photos;
    private final SampleService samples;

    PhotoController(PhotoService photos, SampleService samples) {
        this.photos = photos;
        this.samples = samples;
    }

    @GetMapping("/pets/{petId}/photos")
    ResponseEntity<?> listPhotos(@RequestAttribute("actor") Actor actor, @PathVariable long petId,
                                 @RequestParam(required = false) Integer page,
                                 @RequestParam(required = false) Integer size,
                                 @RequestParam(required = false) String sort) {
        return Api.ok(photos.list(actor, petId, page, size, sort));
    }

    @PostMapping(value = "/photos", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    ResponseEntity<?> upload(@RequestAttribute("actor") Actor actor,
                             @RequestParam(value = "file", required = false) MultipartFile file,
                             @RequestParam(value = "petId", required = false) String petId,
                             @RequestParam(required = false) String shotDate,
                             @RequestParam(required = false) String description,
                             @RequestParam(required = false) String clientRequestId) {
        PhotoService.Upload result = photos.upload(actor, file, petId, shotDate, description, clientRequestId);
        return result.created() ? Api.created(result.photo()) : Api.ok(result.photo());
    }

    @GetMapping("/photos/{photoId}")
    ResponseEntity<?> detail(@RequestAttribute("actor") Actor actor, @PathVariable long photoId) {
        return Api.ok(photos.detail(actor, photoId));
    }

    @PatchMapping("/photos/{photoId}")
    ResponseEntity<?> edit(@RequestAttribute("actor") Actor actor, @PathVariable long photoId,
                           @RequestBody Map<String, Object> body) {
        return Api.ok(photos.edit(actor, photoId, body));
    }

    @DeleteMapping("/photos/{photoId}")
    ResponseEntity<?> delete(@RequestAttribute("actor") Actor actor, @PathVariable long photoId) {
        photos.delete(actor, photoId);
        return Api.noContent();
    }

    @GetMapping("/pets/{petId}/samples")
    ResponseEntity<?> listSamples(@RequestAttribute("actor") Actor actor, @PathVariable long petId,
                                  @RequestParam(required = false) Integer page,
                                  @RequestParam(required = false) Integer size,
                                  @RequestParam(required = false) String sort) {
        return Api.ok(samples.list(actor, petId, page, size, sort));
    }

    @PostMapping("/pets/{petId}/samples")
    ResponseEntity<?> registerSample(@RequestAttribute("actor") Actor actor, @PathVariable long petId,
                                     @RequestBody Map<String, Object> body) {
        return Api.created(samples.register(actor, petId, body));
    }

    @DeleteMapping("/samples/{sampleId}")
    ResponseEntity<?> removeSample(@RequestAttribute("actor") Actor actor, @PathVariable long sampleId) {
        samples.remove(actor, sampleId);
        return Api.noContent();
    }
}
