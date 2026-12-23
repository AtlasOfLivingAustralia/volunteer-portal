# DigiVol   [![CI](https://github.com/AtlasOfLivingAustralia/volunteer-portal/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/AtlasOfLivingAustralia/volunteer-portal/actions/workflows/ci.yml)

The [Atlas of Living Australia], in collaboration with the [Australian Museum], developed [DigiVol]
to harness the power of online volunteers (also known as crowdsourcing) to digitise biodiversity data that is locked 
up in biodiversity collections, field notebooks and survey sheets.

For configuring an embedded external transcription editor, see [external transcription editors](doc/external-transcription.md).

## Running

The ansible inventories are currently out of date.  You can run DigiVol manually by using gradle to build:

```bash
./gradlew assemble
java -jar build/libs/volunteer-portal-*.war
open http://devt.ala.org.au:8080/
```

~~To run up a vagrant instance of DigiVol you can use the volunteer_portal_instance ansible playbook from the
[AtlasOfLivingAustralia/ala-install] repository.  This will deploy a pre-compiled version from the ALA Maven repository.~~

~~*NOTE: Both [vagrant] and [ansible] must be installed first.*~~

~~Then setup the VM and run the playbook:~~

```bash
git clone https://github.com/AtlasOfLivingAustralia/ala-install.git
cd ala-install/vagrant/ubuntu-trusty
vagrant up
cd ../../ansible
ansible-playbook -i inventories/vagrant --user vagrant --private-key ~/.vagrant.d/insecure_private_key --sudo volunteer-portal.yml
```

~~Deploying to a server can be done similarly, though you will need to define an ansible inventory first.~~

## Contributing

DigiVol is a [Grails] v5.3 based web application.  It requires [PostgreSQL] v15 for data storage.  Development follows the 
[git flow] workflow.

### Continuous integration

The [CI workflow](.github/workflows/ci.yml) runs for pushes and pull requests targeting
`master`, `develop`, `integration/**`, `feature/**`, and `hotfix/**`. It uses Java 11,
PostgreSQL 15, and the Gradle wrapper. It creates a disposable database and
`local.properties` for Flyway and jOOQ, then runs `./gradlew assemble` with
`GRAILS_ENV=test`. Like the former Travis build, this does **not** run the test suite.

On successful pushes (never pull requests), CI also runs `./gradlew publish` with
`GRAILS_ENV=production`. The Gradle project version determines whether the artifact goes
to the Nexus snapshots or releases repository. Before enabling the workflow, configure
the GitHub Actions repository secrets `NEXUS_DEPLOY_USERNAME` and
`NEXUS_DEPLOY_PASSWORD` with credentials allowed to publish to Nexus; a push build fails
if either is missing. Nexus and the Grails dependency repository must be reachable and
have certificates trusted by the Java runtime.

After confirming the workflow works, disable the repository's Travis integration and
update any branch protection rules or required status checks to use the GitHub Actions
`build` check. Travis-encrypted variables cannot be reused as GitHub Actions secrets.

For git flow operations you may like to use the `git-flow` command line tools.  Either install [Atlassian SourceTree]
which bundles its own version or install them via:

```bash
# OS X
brew install git-flow
# Ubuntu
apt-get install git-flow
```

[Atlas of Living Australia]: http://www.ala.org.au/
[Australian Museum]: http://australianmuseum.net.au/
[PostgreSQL]: http://postgres.org/
[DigiVol]: http://volunteer.ala.org.au/
[Grails]: http://www.grails.org/
[git flow]: https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow "Gitflow Workflow"
[Atlassian SourceTree]: http://www.sourcetreeapp.com/
[AtlasOfLivingAustralia/ala-install]: https://github.com/AtlasOfLivingAustralia/ala-install
[vagrant]: https://www.vagrantup.com/
[ansible]: http://www.ansible.com/home
