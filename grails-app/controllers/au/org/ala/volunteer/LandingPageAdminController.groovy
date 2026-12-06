package au.org.ala.volunteer

import au.org.ala.web.AlaSecured
import grails.gorm.transactions.Transactional
import grails.converters.JSON
import static org.springframework.http.HttpStatus.CREATED
import static org.springframework.http.HttpStatus.NO_CONTENT

@AlaSecured(value="ROLE_VP_ADMIN", redirectController = "index", redirectAction="notPermitted")
class LandingPageAdminController {

    def fileUploadService
    def projectTypeService
    def projectService

    def index(Integer max) {
        params.max = Math.min(max ?: 10, 100)
        respond LandingPage.list(params), model: [landingPageCount: LandingPage.count()]
    }

    def create() {
        def landingPageInstance = chainModel?.landingPageInstance as LandingPage ?: chainModel?.landingPage as LandingPage
        if (!landingPageInstance) {
            landingPageInstance = new LandingPage(numberOfContributors: 10, label: new HashSet<Label>())
        }
        ['landingPageInstance': landingPageInstance, projectTypes: projectTypeService.getEnabledProjectTypes()]
    }

    def edit (LandingPage landingPageInstance) {
        landingPageInstance = chainModel?.landingPageInstance as LandingPage ?: chainModel?.landingPage as LandingPage ?: landingPageInstance
        if (!landingPageInstance) {
            landingPageInstance = LandingPage.findById(params['id'])
        }
        ['landingPageInstance': landingPageInstance, projectTypes: projectTypeService.getEnabledProjectTypes()]
    }

    def editImage(LandingPage landingPageInstance) {
        respond landingPageInstance
    }

    def editSelections(LandingPage landingPageInstance) {
        final labelCats = LabelCategory.list(sort: 'name').collect { it.name }

        ['landingPageInstance'  : landingPageInstance,
         'labels'               : Label.listOrderByCategory(),
         'labelCats'            : labelCats,
         'projectCount'         : projectService.countPublicLandingPageProjects(landingPageInstance)]
    }

    def filterLabelCategory () {
        log.info("Filtering by category: ${params['category']}")
        def list
        def category = params['category'] ?: null
        if (category != 'all') {
            LabelCategory labelCategory = LabelCategory.findByName(category as String)
            list = Label.findAllByCategory(labelCategory)
        } else {
            list = Label.listOrderByValue()
        }
        render list*.toMap() as JSON
    }

    @Transactional
    def saveProjectLabels(LandingPage landingPageInstance) {
        log.debug("landing page: ${landingPageInstance}")

        if (landingPageInstance.hasErrors()) {
            chain action: "edit", model: ['landingPageInstance': landingPageInstance]
        } else {
            def newLabel = Label.findById(params['tag'])
            log.debug("New label: ${newLabel}")

            if (newLabel) {
                landingPageInstance.label.add(newLabel)
                log.debug("${landingPageInstance.label}")
                landingPageInstance.save(flush: true, failOnError: true)
            } else {
                log.warn("Attempted to add a non-existent tag: ${params['tag']}")
            }
        }

        redirect(action: "editSelections", params: ['id': landingPageInstance.id])
    }

    @Transactional
    def delete(LandingPage landingPage) {

        if (landingPage == null) {
            notFound()
            return
        }

        landingPage.delete flush: true

        request.withFormat {
            form multipartForm {
                flash.message = message(code: 'default.deleted.message', args: [message(code: 'LandingPageAdmin.label', default: 'Landing Page'), landingPage.id])
                redirect action: "index", method: "GET"
            }
            '*' { render status: NO_CONTENT }
        }
    }

    @Transactional
    def save(LandingPage landingPageInstance) {
        if (landingPageInstance.hasErrors() || !landingPageInstance.save(flush: true)) {
            if (!landingPageInstance.id) {
                chain action: "create", model: ['landingPageInstance': landingPageInstance]
            } else {
                chain action: "edit", model: ['landingPageInstance': landingPageInstance]
            }
            return
        }
        flash.message = message(code: 'default.updated.message', args: [message(code: 'LandingPageAdmin.label', default: 'Landing Page'), landingPageInstance.title])
        redirect(action: "edit", params: ['id': landingPageInstance.id])
    }

    @Transactional
    def deleteLabel () {
        def landingPageId = params['landingPageId']
        if (landingPageId.isLong()) {
            def landingPage = LandingPage.findById (landingPageId.toLong())
            def labels = landingPage.label
            def labelIdToRemove = params['selectedLabelId']
            if (labelIdToRemove && labelIdToRemove.isLong()) {
                landingPage.label = labels.grep {label ->
                    label.id != labelIdToRemove.toLong()
                }
                landingPage.save(flush: true)

                render([projectCount: projectService.countPublicLandingPageProjects(landingPage)] as JSON)
            }
        }
    }

    @Transactional
    def uploadImage() {
        Long landingPageId = params['id'].toLong()
        def landingPage = LandingPage.findById (landingPageId)
        def actionParam = params['actionParam']
        log.debug("uploadImage actionParam: ${actionParam}, landingPage: ${landingPage}")
        if (actionParam == 'clear-hero') {
            log.debug("Clearing hero image for landing page: ${landingPage}")
            landingPage.landingPageImage = null
            landingPage.save(flush: true)
            flash.message = message(code: 'landingPageAdmin.image.cleared', default: 'Image removed.')

        } else if (actionParam == 'save-hero') {
            log.debug("Saving hero image for landing page: ${landingPage}")
            def imageFile = request.getFile('heroImage')
            if (imageFile && !imageFile.empty) {
                def allowedMimeTypes = ['image/jpeg', 'image/png']
                if (!allowedMimeTypes.contains(imageFile.getContentType())) {
                    flash.message = "Image must be one of: ${allowedMimeTypes}"
                    redirect(action: "editImage", params: ['id': landingPage.id])
                    return
                }

                def heroImage = fileUploadService.uploadImage('landingPage', imageFile)

                landingPage.landingPageImage = heroImage.name
                landingPage.save(flush: true)
                flash.message = message(code: 'landingPageAdmin.image.uploaded', default: 'Image uploaded.')
            } else {
                flash.message = message(code: 'landingPageAdmin.image.noFile', default: 'Select an image before uploading.')
            }
        }
        redirect(action: "editImage", params: ['id': landingPage.id])
    }
}
