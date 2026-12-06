package au.org.ala.volunteer

import au.org.ala.volunteer.helper.FlybernateSpec
import grails.testing.web.controllers.ControllerUnitTest

import static au.org.ala.volunteer.helper.TaskDataHelper.setupProject
import static au.org.ala.volunteer.helper.TaskDataHelper.setupTasks

class ProjectManagementSortSpec extends FlybernateSpec implements ControllerUnitTest<ProjectController> {

    def "management sorts filtered projects by task count before pagination"() {
        given:
        def empty = setupProject('Sort test empty')
        def emptyLater = setupProject('Sort test empty later')
        def one = setupProject('Sort test one')
        def three = setupProject('Sort test three')
        def excluded = setupProject('Other project')
        def archived = setupProject('Sort test archived')
        def otherInstitution = setupProject('Sort test other institution')
        [emptyLater, one, three, excluded, archived].each {
            it.institution = empty.institution
            it.save(flush: true, failOnError: true)
        }
        archived.archived = true
        archived.save(flush: true, failOnError: true)
        setupTasks(one, 1)
        setupTasks(three, 3)
        setupTasks(excluded, 2)
        setupTasks(archived, 4)
        setupTasks(otherInstitution, 5)

        controller.userService = Stub(UserService) {
            isInstitutionAdmin() >> true
            isSiteAdmin() >> false
            getAdminInstitutionList() >> [empty.institution]
        }
        controller.projectService = Stub(ProjectService) {
            calculateCompletion(_) >> [:]
            isProjectUsingS3(_) >> false
            imageStoreStats() >> [:]
        }
        params.sort = sort
        params.order = direction
        params.q = 'Sort test'
        params.statusFilter = 'active'
        params.institutionFilter = empty.institution.id
        params.max = 2
        params.offset = offset

        when:
        controller.manage()

        then:
        model.archiveProjectInstanceList*.project*.name == expectedNames
        model.archiveProjectInstanceList*.numTasks == expectedCounts
        model.archiveProjectInstanceListSize == 4
        params.sort == sort

        where:
        sort       | direction | offset | expectedNames                                 | expectedCounts
        'numTasks' | 'asc'     | 0      | ['Sort test empty', 'Sort test empty later']  | [0, 0]
        'numTasks' | 'asc'     | 2      | ['Sort test one', 'Sort test three']          | [1, 3]
        'numTasks' | 'desc'    | 0      | ['Sort test three', 'Sort test one']          | [3, 1]
        'numTasks' | 'desc'    | 2      | ['Sort test empty', 'Sort test empty later']  | [0, 0]
        'numTasks' | 'asc'     | 4      | []                                            | []
        'name'     | 'desc'    | 0      | ['Sort test three', 'Sort test one']          | [3, 1]
    }
}
