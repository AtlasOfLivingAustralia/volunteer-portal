package au.org.ala.volunteer

import grails.gorm.transactions.Transactional

@Transactional
class ExternalTranscriptionService {

    def auditService
    def fieldSyncService
    def userService

    String complete(Long taskId, String externalId, String providerId, String userId,
                    Map recordValues, Integer seconds, String userIp) {
        Task task = Task.lock(taskId)
        if (!task) {
            return 'Task not found.'
        }
        task.refresh()
        task.project.refresh()
        task.project.template.refresh()
        if (Transcription.findByTaskAndFullyTranscribedBy(task, userId)) {
            return 'already-complete'
        }
        if (task.project.archived || task.isFullyTranscribed ||
                task.project.template?.viewName != ExternalEditorService.VIEW_NAME ||
                task.project.template?.viewParams?.externalProvider != providerId ||
                task.externalIdentifier != externalId ||
                !auditService.hasCurrentTranscriptionView(task, userId) ||
                (auditService.isTaskLockedForTranscription(task, userId) &&
                        !userService.isAdmin() && !userService.isInstitutionAdmin(task.project.institution))) {
            return 'This task is no longer available for submission.'
        }

        Transcription transcription = task.findUserTranscription(userId)
        if (!transcription && task.project.requiredNumberOfTranscriptions == 1) {
            transcription = task.getExistingEmptyTranscription()
        }
        if (!transcription) {
            transcription = task.addTranscription()
        }
        if (seconds) {
            transcription.timeToTranscribe = seconds
            task.timeToTranscribe = (task.timeToTranscribe ?: 0) + seconds
        }
        fieldSyncService.syncFields(task, recordValues, userId, true, false, null,
                fieldSyncService.truncateFieldsForProject(task.project), userIp, transcription)
        if (task.hasErrors()) {
            throw new IllegalStateException("Could not save external transcription for task ${task.id}")
        }
        null
    }
}
