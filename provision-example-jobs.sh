#!/bin/bash
set -eux
domain=$(hostname --fqdn)
source /vagrant/jenkins-cli.sh


#
# create example jobs.
# see https://jenkins.io/doc/pipeline/steps/
# see https://javadoc.jenkins.io/jenkins/model/Jenkins.html
# see https://javadoc.jenkins.io/plugin/workflow-job/org/jenkinsci/plugins/workflow/job/WorkflowJob.html
# see https://javadoc.jenkins.io/plugin/workflow-cps/org/jenkinsci/plugins/workflow/cps/CpsFlowDefinition.html
# see https://javadoc.jenkins.io/hudson/model/FreeStyleProject.html
# see https://javadoc.jenkins.io/hudson/model/Label.html
# see https://javadoc.jenkins.io/hudson/tasks/Shell.html
# see https://javadoc.jenkins.io/hudson/tasks/ArtifactArchiver.html
# see https://javadoc.jenkins.io/hudson/tasks/BatchFile.html
# see https://javadoc.jenkins.io/plugin/mailer/hudson/tasks/Mailer.html
# see https://github.com/jenkinsci/powershell-plugin/blob/master/src/main/java/hudson/plugins/powershell/PowerShell.java
# see https://github.com/jenkinsci/git-plugin/blob/master/src/main/java/hudson/plugins/git/GitSCM.java
# see https://github.com/jenkinsci/git-plugin/blob/master/src/main/java/hudson/plugins/git/extensions/impl/CleanBeforeCheckout.java

# create the dump-environment folder to contain all of our dump jobs.
jgroovy = <<'EOF'
import jenkins.model.Jenkins
import com.cloudbees.hudson.plugins.folder.Folder

folder = new Folder(Jenkins.instance, 'dump-environment')
folder.save()

Jenkins.instance.add(folder, folder.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.Shell

folder = Jenkins.instance.getItem('dump-environment')

project = new FreeStyleProject(folder, 'linux')
project.assignedLabel = new LabelAtom('linux')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildersList.add(new Shell(
'''\
cat /etc/lsb-release
uname -a
env
locale
id
'''))

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

folder = Jenkins.instance.getItem('dump-environment')

project = new WorkflowJob(folder, 'linux-pipeline')
project.definition = new CpsFlowDefinition("""\
pipeline {
    agent {
        label 'linux'
    }
    stages {
        stage('Build') {
            steps {
                sh '''
cat /etc/lsb-release
uname -a
env
locale
id
'''
            }
        }
    }
}
""",
true)

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.powershell.PowerShell
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.BatchFile

folder = Jenkins.instance.getItem('dump-environment')

project = new FreeStyleProject(folder, 'windows')
project.assignedLabel = new LabelAtom('windows')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildersList.add(new BatchFile(
'''\
ver
set
whoami /all
'''))
project.buildersList.add(new PowerShell(
'''\
function Write-Title($title) {
    Write-Host "`n#`n# $title`n"
}

Write-Title 'PATH Environment Variable'
$env:PATH -split ';'

Write-Title '[Environment]::OSVersion'
[Environment]::OSVersion | Format-Table -AutoSize

Write-Title '$PSVersionTable'
$PSVersionTable | Format-Table -AutoSize
''', true, true, null))

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

folder = Jenkins.instance.getItem('dump-environment')

project = new WorkflowJob(folder, 'windows-pipeline')
project.definition = new CpsFlowDefinition("""\
pipeline {
    agent {
        label 'windows'
    }
    stages {
        stage('Build') {
            steps {
                bat '''
ver
set
whoami /all
'''
                powershell '''
function Write-Title(\$title) {
    Write-Host "`n#`n# \$title`n"
}

Write-Title 'PATH Environment Variable'
\$env:PATH -split ';'

Write-Title '[Environment]::OSVersion'
[Environment]::OSVersion | Format-Table -AutoSize

Write-Title '\$PSVersionTable'
\$PSVersionTable | Format-Table -AutoSize
'''
            }
        }
    }
}
""",
true)

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.powershell.PowerShell
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.BatchFile

folder = Jenkins.instance.getItem('dump-environment')

project = new FreeStyleProject(folder, 'windows-wslc')
project.assignedLabel = new LabelAtom('windows')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildersList.add(new PowerShell(
'''\
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap {
    Write-Output "ERROR: $_"
    Write-Output (($_.ScriptStackTrace -split '\\r?\\n') -replace '^(.*)$','ERROR: $1')
    Write-Output (($_.Exception.ToString() -split '\\r?\\n') -replace '^(.*)$','ERROR EXCEPTION: $1')
    Exit 1
}

function Write-Title($title) {
    Write-Host "`n#`n# $title`n"
}

Write-Title 'wslc version'
wslc --version

Write-Title 'wslc run hello-world'
wslc run --rm hello-world
if ($LASTEXITCODE) {
    throw "wslc run hello-world failed with exit code $LASTEXITCODE"
}
''', true, true, null))

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.powershell.PowerShell
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.BatchFile

folder = Jenkins.instance.getItem('dump-environment')

project = new FreeStyleProject(folder, 'windows-podman')
project.assignedLabel = new LabelAtom('windows')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildersList.add(new PowerShell(
'''\
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap {
    Write-Output "ERROR: $_"
    Write-Output (($_.ScriptStackTrace -split '\\r?\\n') -replace '^(.*)$','ERROR: $1')
    Write-Output (($_.Exception.ToString() -split '\\r?\\n') -replace '^(.*)$','ERROR EXCEPTION: $1')
    Exit 1
}

function Write-Title($title) {
    Write-Host "`n#`n# $title`n"
}

Write-Title 'Podman version'
podman --version

Write-Title 'Podman machine info'
podman machine info

# create the podman machine when it does not exist.
$machine = podman machine inspect | ConvertFrom-Json
if ($LASTEXITCODE -eq 125) {
    Write-Title 'Podman machine init'
    podman machine init --now --memory=1024
    if ($LASTEXITCODE) {
        throw "podman machine init failed with exit code $LASTEXITCODE"
    }
    $machine = podman machine inspect | ConvertFrom-Json
} elseif ($LASTEXITCODE) {
    throw "podman machine inspect failed with exit code $LASTEXITCODE"
}

# start the podman machine when it is stopped.
if ($machine.State -eq 'stopped') {
    Write-Title 'Podman machine start'
    podman machine start
    if ($LASTEXITCODE) {
        throw "podman machine start failed with exit code $LASTEXITCODE"
    }
}

Write-Title 'Podman run hello-world'
podman run --rm hello-world
if ($LASTEXITCODE) {
    throw "podman run hello-world failed with exit code $LASTEXITCODE"
}
''', true, true, null))

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

folder = Jenkins.instance.getItem('dump-environment')

project = new WorkflowJob(folder, 'windows-docker-dump-environment')
project.definition = new CpsFlowDefinition("""\
pipeline {
    agent {
        docker {
            label 'windows && docker'
            image 'mcr.microsoft.com/windows/nanoserver:ltsc2025'
        }
    }
    stages {
        stage('Build') {
            steps {
                bat '''
                    ver
                    set | sort
                    '''.stripIndent()
            }
        }
    }
}
""",
true)

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

folder = Jenkins.instance.getItem('dump-environment')

project = new WorkflowJob(folder, 'linux-docker-dump-environment')
project.definition = new CpsFlowDefinition("""\
pipeline {
    agent {
        docker {
            label 'linux && docker'
            image 'debian:trixie-slim'
        }
    }
    stages {
        stage('Build') {
            steps {
                sh '''
                    cat /etc/os-release
                    uname -a
                    env | sort
                    '''.stripIndent()
            }
        }
    }
}
""",
true)

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

folder = Jenkins.instance.getItem('dump-environment')

project = new WorkflowJob(folder, 'linux-podman-dump-environment')
project.definition = new CpsFlowDefinition("""\
pipeline {
    agent {
        docker {
            label 'linux && podman'
            image 'debian:trixie-slim'
        }
    }
    stages {
        stage('Build') {
            steps {
                sh '''
                    cat /etc/os-release
                    uname -a
                    env | sort
                    '''.stripIndent()
            }
        }
    }
}
""",
true)

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

scm = new GitSCM('https://github.com/rgl/ubuntu-docker-compose-example.git')
scm.branches = [new BranchSpec('*/master')]
scm.extensions.add(new CleanBeforeCheckout())

project = new WorkflowJob(Jenkins.instance, 'ubuntu-docker-compose-example')
project.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

scm = new GitSCM('https://github.com/rgl/ubuntu-podman-compose-example.git')
scm.branches = [new BranchSpec('*/main')]
scm.extensions.add(new CleanBeforeCheckout())

project = new WorkflowJob(Jenkins.instance, 'ubuntu-podman-compose-example')
project.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

scm = new GitSCM('https://github.com/rgl/windows-docker-compose-example.git')
scm.branches = [new BranchSpec('*/master')]
scm.extensions.add(new CleanBeforeCheckout())

project = new WorkflowJob(Jenkins.instance, 'windows-docker-compose-example')
project.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.Shell

folder = Jenkins.instance.getItem('dump-environment')

project = new FreeStyleProject(folder, 'macos')
project.assignedLabel = new LabelAtom('macos')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildersList.add(new Shell(
'''\
system_profiler SPSoftwareDataType
sw_vers
uname -a
env
locale
id
'''))

folder.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.Shell

project = new FreeStyleProject(Jenkins.instance, 'example-execute-shell-windows')
project.assignedLabel = new LabelAtom('windows')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildersList.add(new Shell(
'''\
#!bash
# NB The above line resets the shell shebang line from the default "#!sh -xe".
#    See https://wiki.jenkins.io/display/JENKINS/Shells
# initialize the shell in msys mode.
MSYS2_PATH_TYPE=inherit; source shell msys; set -eux
echo "The shell is at $SHELL"
echo "The shell options are $-"
echo 'The PATH is:'
echo "$PATH" | tr : '\\n' | sed -E 's,(.+),    \\1,g'
uname -a
mount
df -h
env | sort
pacman -Q
'''))
project.buildersList.add(new Shell(
'''\
#!bash
# initialize the shell in ucrt64 mode to have access to gcc from the mingw-w64-ucrt-x86_64-gcc package.
MSYS2_PATH_TYPE=inherit; source shell ucrt64; set -eux
echo "The shell is at $SHELL"
echo "The shell options are $-"
echo 'The PATH is:'
echo "$PATH" | tr : '\\n' | sed -E 's,(.+),    \\1,g'
uname -a
mount
df -h
env | sort
gcc --version
cat >hello-world.c <<"EOC"
#include <stdio.h>
void main() {
    puts("Hello World!");
}
EOC
gcc -O2 -ohello-world.exe hello-world.c
strip hello-world.exe
ldd hello-world.exe
./hello-world.exe
'''))

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.model.labels.LabelAtom
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.Shell

project = new FreeStyleProject(Jenkins.instance, 'example-greeter-service-wcf-netframework')
project.assignedLabel = new LabelAtom('windows')
project.buildWrappersList.add(new TimestamperBuildWrapper())

project.scm = new GitSCM('https://github.com/rgl/example-greeter-service-wcf-netframework.git')
project.scm.branches = [new BranchSpec('*/master')]
project.scm.extensions.add(new CleanBeforeCheckout())

project.buildersList.add(new Shell(
'''\
#!bash
MSYS2_PATH_TYPE=inherit; source shell ucrt64; set -eux

# show details about the current windows user account.
/c/Windows/System32/whoami.exe -all

# build the solution.
MSBuild.exe -m -p:Configuration=Debug -t:restore -t:build

# start the service in background.
#./GreeterService/bin/Debug/GreeterService.exe --wait-for-debugger &
./GreeterService/bin/Debug/GreeterService.exe --endpoints pipe &
sleep 2

# execute the client against the service.
./GreeterPipeClient/bin/Debug/GreetPipeClient.exe
'''))

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import hudson.plugins.powershell.PowerShell
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.ArtifactArchiver
import hudson.tasks.BatchFile
import hudson.tasks.Mailer

project = new FreeStyleProject(Jenkins.instance, 'MailBounceDetector')
project.assignedLabel = new LabelAtom('vs2026')
project.buildWrappersList.add(new TimestamperBuildWrapper())

//
// add the git repository.

project.scm = new GitSCM('https://github.com/rgl/MailBounceDetector.git')
project.scm.branches = [new BranchSpec('*/master')]
project.scm.extensions.add(new CleanBeforeCheckout())

//
// add build steps.

project.buildersList.add(new PowerShell(
'''\
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap {
    Write-Output "ERROR: $_"
    Write-Output (($_.ScriptStackTrace -split '\\r?\\n') -replace '^(.*)$','ERROR: $1')
    Write-Output (($_.Exception.ToString() -split '\\r?\\n') -replace '^(.*)$','ERROR EXCEPTION: $1')
    Exit 1
}
function exec([ScriptBlock]$externalCommand, [string]$stderrPrefix='', [int[]]$successExitCodes=@(0)) {
    $eap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        &$externalCommand 2>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) {
                "$stderrPrefix$_"
            } else {
                "$_"
            }
        }
        if ($LASTEXITCODE -notin $successExitCodes) {
            throw "$externalCommand failed with exit code $LASTEXITCODE"
        }
        if ($LASTEXITCODE -ne 0) {
            # force $LASTEXITCODE to 0 and $? to $true. these are normally checked
            # by the CI system to known whether the command was successful or not.
            $global:LASTEXITCODE = 0
            $? | Out-Null
        }
    } finally {
        $ErrorActionPreference = $eap
    }
}

exec { ./build.ps1 dependencies }
exec { ./build.ps1 build }
exec { ./build.ps1 test }
''', true, true, null))

//
// add post-build steps.

project.publishersList.add(
    new ArtifactArchiver('**/*.nupkg,**/*-report.*'))
project.publishersList.add(
    new Mailer('jenkins@example.com', true, false))

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

scm = new GitSCM('https://github.com/rgl/MailBounceDetector.git')
scm.branches = [new BranchSpec('*/master')]
scm.extensions.add(new CleanBeforeCheckout())

project = new WorkflowJob(Jenkins.instance, 'MailBounceDetector-pipeline')
project.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import com.cloudbees.hudson.plugins.folder.computed.DefaultOrphanedItemStrategy
import com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger
import jenkins.branch.BranchSource
import jenkins.model.Jenkins
import jenkins.plugins.git.GitSCMSource
import jenkins.plugins.git.traits.BranchDiscoveryTrait
import jenkins.plugins.git.traits.CleanBeforeCheckoutTrait
import org.jenkinsci.plugins.workflow.multibranch.WorkflowMultiBranchProject

scm = new GitSCMSource('https://github.com/rgl/MailBounceDetector.git')
scm.traits = [
    new BranchDiscoveryTrait(),
    new CleanBeforeCheckoutTrait()]

project = new WorkflowMultiBranchProject(Jenkins.instance, 'MailBounceDetector-multibranch-pipeline')
project.sourcesList.add(new BranchSource(scm))
project.projectFactory.scriptPath = 'Jenkinsfile'
project.addTrigger(new PeriodicFolderTrigger('1d'))
project.orphanedItemStrategy = new DefaultOrphanedItemStrategy(
    true,   // pruneDeadBranches
    -1,     // daysToKeepStr
    3)      // numToKeepStr
//project.scheduleBuild2(0) // schedule a Scan Multibranch Pipeline and Build all branches.

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

scm = new GitSCM('https://github.com/rgl/example-dotnet-source-link.git')
scm.branches = [new BranchSpec('*/master')]
scm.extensions.add(new CleanBeforeCheckout())

project = new WorkflowJob(Jenkins.instance, 'example-dotnet-source-link-pipeline')
project.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import hudson.plugins.powershell.PowerShell
import hudson.plugins.timestamper.TimestamperBuildWrapper

project = new FreeStyleProject(Jenkins.instance, 'example-dotnet-source-link')
project.assignedLabel = new LabelAtom('vs2026')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.scm = new GitSCM('https://github.com/rgl/example-dotnet-source-link.git')
project.scm.branches = [new BranchSpec('*/master')]
project.scm.extensions.add(new CleanBeforeCheckout())
project.buildersList.add(new PowerShell(
'''\
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap {
    Write-Output "ERROR: $_"
    Write-Output (($_.ScriptStackTrace -split '\\r?\\n') -replace '^(.*)$','ERROR: $1')
    Write-Output (($_.Exception.ToString() -split '\\r?\\n') -replace '^(.*)$','ERROR EXCEPTION: $1')
    Exit 1
}
function exec([ScriptBlock]$externalCommand, [string]$stderrPrefix='', [int[]]$successExitCodes=@(0)) {
    $eap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        &$externalCommand 2>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) {
                "$stderrPrefix$_"
            } else {
                "$_"
            }
        }
        if ($LASTEXITCODE -notin $successExitCodes) {
            throw "$externalCommand failed with exit code $LASTEXITCODE"
        }
        if ($LASTEXITCODE -ne 0) {
            # force $LASTEXITCODE to 0 and $? to $true. these are normally checked
            # by the CI system to known whether the command was successful or not.
            $global:LASTEXITCODE = 0
            $? | Out-Null
        }
    } finally {
        $ErrorActionPreference = $eap
    }
}

exec { ./build.ps1 build }
exec { ./build.ps1 test }
''', true, true, null))

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.model.labels.LabelExpression.And
import hudson.plugins.powershell.PowerShell
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.plugins.ws_cleanup.Pattern
import hudson.plugins.ws_cleanup.Pattern.PatternType
import hudson.plugins.ws_cleanup.PreBuildCleanup
import jenkins.model.Jenkins
import org.jenkinsci.plugins.credentialsbinding.impl.SecretBuildWrapper
import org.jenkinsci.plugins.credentialsbinding.impl.UsernamePasswordMultiBinding

project = new FreeStyleProject(Jenkins.instance, 'windows-vagrant-vsphere-example')
project.assignedLabel = new And(new LabelAtom('windows'), new LabelAtom('vagrant'))
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.buildWrappersList.add(new PreBuildCleanup(
    [
        new Pattern('.vagrant/**', PatternType.EXCLUDE)
    ],          // patterns
    false,      // deleteDirs
    null,       // cleanupParameter
    null,       // externalDelete
    false       // disableDeferredWipeout
))
project.buildWrappersList.add(new SecretBuildWrapper([
    new UsernamePasswordMultiBinding(
        'VAGRANT_VSPHERE_USERNAME',
        'VAGRANT_VSPHERE_PASSWORD',
        'vagrant-vsphere'),
]))
project.buildersList.add(new PowerShell(
'''\
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
trap {
    Write-Output "ERROR: $_"
    Write-Output (($_.ScriptStackTrace -split '\\r?\\n') -replace '^(.*)$','ERROR: $1')
    Write-Output (($_.Exception.ToString() -split '\\r?\\n') -replace '^(.*)$','ERROR EXCEPTION: $1')
    Exit 1
}

function vagrant {
    vagrant.exe @Args | Out-String -Stream -Width ([int]::MaxValue)
    if ($LASTEXITCODE) {
        throw "$(@('vagrant')+$Args | ConvertTo-Json -Compress) failed with exit code $LASTEXITCODE"
    }
}

Set-Content -Encoding Ascii -Path Get-MachineSID.ps1 -Value @'
# see https://gist.github.com/IISResetMe/36ef331484a770e23a81
function Get-MachineSID {
    param(
        [switch]$DomainSID
    )

    # Retrieve the Win32_ComputerSystem class and determine if machine is a Domain Controller
    $WmiComputerSystem = Get-WmiObject -Class Win32_ComputerSystem
    $IsDomainController = $WmiComputerSystem.DomainRole -ge 4

    if ($IsDomainController -or $DomainSID) {
        # We grab the Domain SID from the DomainDNS object (root object in the default NC)
        $Domain    = $WmiComputerSystem.Domain
        $SIDBytes = ([ADSI]"LDAP://$Domain").objectSid | %{$_}
        New-Object System.Security.Principal.SecurityIdentifier -ArgumentList ([Byte[]]$SIDBytes),0
    } else {
        # Going for the local SID by finding a local account and removing its Relative ID (RID)
        $LocalAccountSID = Get-WmiObject -Query "SELECT SID FROM Win32_UserAccount WHERE LocalAccount = 'True'" | Select-Object -First 1 -ExpandProperty SID
        $MachineSID      = ($p = $LocalAccountSID -split "-")[0..($p.Length-2)]-join"-"
        New-Object System.Security.Principal.SecurityIdentifier -ArgumentList $MachineSID
    }
}
echo "This Computer SID is $(Get-MachineSID)"
'@

# required environment variables.
# NB VAGRANT_VSPHERE_USERNAME and VAGRANT_VSPHERE_PASSWORD come from the vagrant-vsphere jenkins credential.
$env:VAGRANT_VSPHERE_HOST = 'vsphere.example.com'
$env:VAGRANT_VSPHERE_DATA_CENTER_NAME = 'Datacenter'
$env:VAGRANT_VSPHERE_DATA_STORE_NAME = 'Datastore'
$env:VAGRANT_VSPHERE_COMPUTE_RESOURCE_NAME = 'Cluster'
$env:VAGRANT_VSPHERE_TEMPLATE_NAME = 'vagrant-templates/windows-2025-amd64'
$env:VAGRANT_VSPHERE_VM_BASE_PATH = '/vagrant-examples'
$env:VAGRANT_VSPHERE_VM_NAME = $env:JOB_NAME -replace '[^A-Za-z0-9]','-'
$env:VAGRANT_VSPHERE_VLAN = 'vagrant'
$env:VAGRANT_USERNAME = 'vagrant'
$env:VAGRANT_PASSWORD = 'vagrant'

# make sure to always start from a fresh environment.
# NB for this to work you must retain the .vagrant directory between job executions.
# NB we cannot use `vagrant destroy -f` when the job does a git clean before checkout;
#    to make this example work in all cases, we manually delete the vm with govc.
Write-Host 'Destroying previous NG VM...'
$env:GOVC_INSECURE = '1'
$env:GOVC_URL = "https://$env:VAGRANT_VSPHERE_HOST/sdk"
$env:GOVC_USERNAME = $env:VAGRANT_VSPHERE_USERNAME
$env:GOVC_PASSWORD = $env:VAGRANT_VSPHERE_PASSWORD
$vmIpath = "/$env:VAGRANT_VSPHERE_DATA_CENTER_NAME/vm$env:VAGRANT_VSPHERE_VM_BASE_PATH/$env:VAGRANT_VSPHERE_VM_NAME"
govc vm.destroy --vm.ipath $vmIpath

Set-Content -Encoding Ascii -Path Vagrantfile -Value @'
Vagrant.configure(2) do |config|
    config.vm.box = 'windows-2025-amd64'
    config.vm.provider "vsphere" do |vsphere, override|
        vsphere.name = ENV['VAGRANT_VSPHERE_VM_NAME']
        vsphere.notes = "Created from the #{ENV['BUILD_URL']} job running at the #{ENV['NODE_NAME']} jenkins node"
        # TODO custom_attribute can only set values on existing attributes... see how to create them.
        #      see https://github.com/nsidc/vagrant-vsphere/issues/260
        # vsphere.custom_attribute('JENKINS_NODE_NAME', ENV['NODE_NAME'])
        # vsphere.custom_attribute('JENKINS_JOB_NAME', ENV['JOB_NAME'])
        # vsphere.custom_attribute('JENKINS_BUILD_URL', ENV['BUILD_URL'])
        # vsphere.custom_attribute('timestamp', Time.now.to_s)
        vsphere.cpu_count = 2
        vsphere.memory_mb = 4*1024
        vsphere.ip_address_timeout = 720
        vsphere.insecure = true # TODO fix this.
        # use the windows customization spec. the spec should be configured as:
        #       Name:                   windows
        #       OS type:                Windows
        #       OS options:             Generate new security ID
        #       Registration info:      Owner name: vagrant Organization: vagrant
        #       Computer name:          Use Virtual Machine name
        #       Product key:            No product key specified
        #       Administrator log in:   Do not log in automatically as Administrator
        #       Time zone:              (GMT+00:00) Dublin, Edinburgh, Lisbon, London
        #       Network type:           Standard
        #       Workgroup/Domain:       Workgroup: WORKGROUP
        #   see Create a Customization Specification for Windows at https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.vm_admin.doc/GUID-CAEB6A70-D1CF-446E-BC64-EC42CDB47117.html
        vsphere.customization_spec_name = 'windows'
        #vsphere.wait_for_sysprep = true
        vsphere.host = ENV['VAGRANT_VSPHERE_HOST']
        vsphere.data_center_name = ENV['VAGRANT_VSPHERE_DATA_CENTER_NAME']
        vsphere.data_store_name = ENV['VAGRANT_VSPHERE_DATA_STORE_NAME']
        vsphere.compute_resource_name = ENV['VAGRANT_VSPHERE_COMPUTE_RESOURCE_NAME']
        vsphere.user = ENV['VAGRANT_VSPHERE_USERNAME']
        vsphere.password = ENV['VAGRANT_VSPHERE_PASSWORD']
        vsphere.template_name = ENV['VAGRANT_VSPHERE_TEMPLATE_NAME']
        vsphere.vm_base_path = ENV['VAGRANT_VSPHERE_VM_BASE_PATH']
        vsphere.vlan = ENV['VAGRANT_VSPHERE_VLAN']
        override.vm.guest = :windows
        override.vm.communicator = "winrm"
        override.vm.boot_timeout = 720
        override.winrm.username = ENV['VAGRANT_USERNAME']
        override.winrm.password = ENV['VAGRANT_PASSWORD']
        override.winrm.timeout = 720 # default 60
        override.winrm.retry_limit = 72 # default 3
        override.winrm.retry_delay = 10 # default 10
        # disable the default vagrant share because we cannot share an SMB folder on windows without
        # administrator privileges... instead we'll use the vagrant scp command.
        # NB under the hood vagrant uses the following command to create an smb share, e.g.:
        #       net share vgt-a5fe3e6833fe42a62caff803690ba6fa-6ad5fdbcbf2eaa93bd62f92333a2e6e5=C:/example /unlimited /GRANT:Everyone,Full /REMARK:vgt-a5fe3e6833fe42a62caff803690ba6fa-6ad5fdbcbf2eaa93bd62f92333a2e6e5
        #    see https://github.com/hashicorp/vagrant/blob/v2.2.4/plugins/hosts/windows/cap/smb.rb#L96
        #    see https://github.com/hashicorp/vagrant/blob/v2.2.4/plugins/hosts/windows/scripts/set_share.ps1
        override.vm.synced_folder '.', '/vagrant', disabled: true
    end
    config.vm.provision "shell", path: "Get-MachineSID.ps1"
    config.vm.provision "shell", inline: "iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1'))"
end
'@

# make sure to always start from a fresh environment.
# NB for this to work you must retain the .vagrant directory between job executions.
vagrant destroy -f

# start the environment.
vagrant up --provider=vsphere
try {
    # get the vm ip address into a variable.
    $vmIpAddress = vagrant ssh-config | ForEach-Object {if ($_ -match 'HostName (.+)') {$matches[1]}} | Select-Object -First 1
    Write-Host "VM IP Address: $vmIpAddress"

    # execute some commands.
    vagrant execute -c 'whoami /all'
    vagrant execute --sudo -c 'whoami /all'

    # copy a host file to a guest directory.
    vagrant scp Vagrantfile :c:/tmp

    # copy a guest file to a host directory.
    mkdir -Force tmp | Out-Null
    vagrant scp :c:/tmp/Vagrantfile tmp
} finally {
    # finally destroy it.
    vagrant destroy -f
}
''', true, true, null))

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.ArtifactArchiver
import hudson.tasks.Shell

project = new FreeStyleProject(Jenkins.instance, 'minimal-cocoa-app')
project.assignedLabel = new LabelAtom('macos')
project.buildWrappersList.add(new TimestamperBuildWrapper())
project.scm = new GitSCM('https://github.com/rgl/minimal-cocoa-app.git')
project.scm.branches = [new BranchSpec('*/master')]
project.scm.extensions.add(new CleanBeforeCheckout())
project.buildersList.add(new Shell(
'''\
make build
'''))
project.buildersList.add(new Shell(
'''\
# package as a tarball
tar czf minimal-cocoa-app.app.tgz minimal-cocoa-app.app

# package as a dmg
[[ -d make_dmg ]] || git clone https://github.com/rgl/make_dmg.git
cd make_dmg
[[ -f background.png ]] || curl -sLO http://bitbucket.org/rgl/make_dmg/downloads/background.png
./make_dmg \
    -image background.png \
    -file 144,144 ../minimal-cocoa-app.app \
    -symlink 416,144 /Applications \
    -convert UDBZ \
    ../minimal-cocoa-app.dmg
'''))
project.publishersList.add(
    new ArtifactArchiver('*.tgz,*.dmg'))

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import org.jenkinsci.plugins.workflow.job.WorkflowJob

scm = new GitSCM('https://github.com/rgl/jenkins-validate-jwt.git')
scm.branches = [new BranchSpec('*/main')]
scm.extensions.add(new CleanBeforeCheckout())

project = new WorkflowJob(Jenkins.instance, 'jenkins-validate-jwt')
project.definition = new CpsScmFlowDefinition(scm, 'Jenkinsfile')

Jenkins.instance.add(project, project.name)
EOF

jgroovy = <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.model.labels.LabelAtom
import hudson.plugins.git.BranchSpec
import hudson.plugins.git.extensions.impl.CleanBeforeCheckout
import hudson.plugins.git.GitSCM
import hudson.plugins.timestamper.TimestamperBuildWrapper
import hudson.tasks.Shell

project = new FreeStyleProject(Jenkins.instance, 'hello-world-electron')
project.assignedLabel = new LabelAtom('windows')
project.buildWrappersList.add(new TimestamperBuildWrapper())

project.scm = new GitSCM('https://github.com/rgl/hello-world-electron.git')
project.scm.branches = [new BranchSpec('*/master')]
project.scm.extensions.add(new CleanBeforeCheckout())

project.buildersList.add(new Shell(
'''\
#!bash
MSYS2_PATH_TYPE=inherit; source shell msys; set -eux

# show details about the current windows user account.
/c/Windows/System32/whoami.exe -all

# build.
make dist
'''))

Jenkins.instance.add(project, project.name)
EOF
