#!/bin/bash

####+BEGIN: bx:bash:top-of-file :vc "cvs" partof: "bystar" :copyleft "halaal+brief"
# {{{ DBLOCK-top-of-file
typeset RcsId="$Id: lcaGcipherDebBinsPrep.sh,v 1.4 2020-02-03 01:28:39 lsipusr Exp $"
# Copyright (c) 2011 Neda Communications, Inc. -- http://www.neda.com
# See PLPC-120001 for restrictions.
# This is a Halaal Poly-Existential intended to remain perpetually Halaal. 
# }}} DBLOCK-top-of-file
####+END:

####+BEGIN: bx:bsip:bash:seed-spec :types "seedSubjectBinsPrepDist.sh"
SEED="
*  /[dblock]/ /Seed/ :: [[file:/bisos/core/bsip/bin/seedSubjectBinsPrepDist.sh]] | 
"
FILE="
*  /This File/ :: /bisos/bsip/bin/lcaVagrantBinsPrep.sh 
"
if [ "${loadFiles}" == "" ] ; then
    /bisos/core/bsip/bin/seedSubjectBinsPrepDist.sh -l $0 "$@" 
    exit $?
fi
####+END:

# {{{ NOTES/Status:

# OBSOLETED (2026-12-30) by vagrantBaseBoxes-sbom.pcs of bisos.vagrantBaseBoxes (its AI-WorkPlan.org 2.1),
# which absorbs it for a Debian 13 box: vagrant and vagrant-libvirt from Debian (no vagrant plugin
# install, no hold), packer from HashiCorp's apt repository. Materialized by the CBM leaf
# platform/virt/induct/kvmImages (kvmImages-cbs.pcs). Kept for reference only; do not run.

function vis_describe {  cat  << _EOF_
OBSOLETED (2026-12-30) -- Use vagrantBaseBoxes-sbom.pcs (bisos.vagrantBaseBoxes) instead.
It purged and held Debian's vagrant-libvirt and installed the vagrant plugin; on Debian 13
Debian's package is used, and packer comes from HashiCorp's apt repository.
_EOF_
}

# }}}

# {{{ Components List

#apt-cache search something | egrep '^something'


itemOrderedList=( 
    "vagrant"
    "vagrantPlugins"
    # "vagrantDebUpstream"
    "packer_addRepo" 
    "packer" 

)

# }}}


_CommentBegin_
*      ======[[elisp:(org-cycle)][Fold]]====== Module Specific Additions -- examplesHook
_CommentEnd_


function examplesHookPost {
  cat  << _EOF_
----- OBSOLETED (2026-12-30) -- Use: vagrantBaseBoxes-sbom.pcs -i sbom_fullUpdate -------
----- ADDITIONS -------
${G_myName} -i moduleDescription
${G_myName} ${extraInfo} -i repositoryAdd
_EOF_
}


####+BEGIN: bx:dblock:lsip:binsprep:apt :module "vagrant"
_CommentBegin_
*  [[elisp:(org-cycle)][| ]]  [[elisp:(blee:ppmm:org-mode-toggle)][Nat]] [[elisp:(beginning-of-buffer)][Top]] [[elisp:(delete-other-windows)][(1)]] || Apt-Pkg       :: vagrant [[elisp:(org-cycle)][| ]]
_CommentEnd_
item_vagrant () { distFamilyGenerationHookRun binsPrep_vagrant; }

binsPrep_vagrant_DEFAULT_DEFAULT () { binsPrepAptPkgNameSet "vagrant"; }

####+END:

item_vagrantDebUpstream () {
  distFamilyGenerationHookRun binsPrep_vagrantDebUpstream
}

binsPrep_vagrantDebUpstream_OBSOLETED_DEFAULT_DEFAULT () {
    mmaThisPkgName="na"
    mmaPkgDebianName="${mmaThisPkgName}"
    mmaPkgDebianMethod="custom"  #  or "apt" no need for customInstallScript but with binsPrep_installPostHook

    function customInstallScript {
        lpDo sudo dpkg --purge --force-all vagrant

        inBaseDirDo /tmp wget https://releases.hashicorp.com/vagrant/2.2.10/vagrant_2.2.10_x86_64.deb
    
        opDo sudo dpkg -i /tmp/vagrant_2.2.10_x86_64.deb
    }
}

item_vagrantPlugins () {
  distFamilyGenerationHookRun binsPrep_vagrantPlugins
}

binsPrep_vagrantPlugins_DEFAULT_DEFAULT () {
    mmaThisPkgName="na"
    mmaPkgDebianName="${mmaThisPkgName}"
    mmaPkgDebianMethod="custom"  #  or "apt" no need for customInstallScript but with binsPrep_installPostHook

    function customInstallScript {

        function installVagrantLibvirtPlugin {
            # In Feb 2024 Taken from: https://vagrant-libvirt.github.io/vagrant-libvirt/installation.html
            lpDo sudo apt-get -y purge vagrant-libvirt
            lpDo sudo apt-mark hold vagrant-libvirt
            lpDo sudo apt-get install -ylibvirt-daemon-system libvirt-dev ebtables libguestfs-tools
            lpDo sudo apt-get install -y vagrant ruby-fog-libvirt
            lpDo sudo apt-get -y install libvirt-dev  # importnat and not in the instructions MB-2024-2-29

            lpDo vagrant plugin install vagrant-libvirt
        }
        lpDo installVagrantLibvirtPlugin
        
        # lpDo echo DEPRECATED -- vagrant plugin install vagrant-disksize

        lpDo vagrant plugin list
    }
}


####+BEGIN: bx:dblock:lsip:binsprep:apt :module "packer"
_CommentBegin_
*  [[elisp:(org-cycle)][| ]]  [[elisp:(blee:ppmm:org-mode-toggle)][Nat]] [[elisp:(beginning-of-buffer)][Top]] [[elisp:(delete-other-windows)][(1)]] || Apt-Pkg       :: packer [[elisp:(org-cycle)][| ]]
_CommentEnd_
item_packer () { distFamilyGenerationHookRun binsPrep_packer; }

binsPrep_packer_DEFAULT_DEFAULT () { binsPrepAptPkgNameSet "packer"; }

####+END:


_CommentBegin_
*      ======[[elisp:(org-cycle)][Fold]]====== Apt-Pkg: packer_addRepo
_CommentEnd_

vis_repositoryAdd () {
    # apt-key and apt-add-repository are deprecated/removed (Debian trixie).
    # Use the keyrings + signed-by mechanism instead.
    opDo sudo install -d -m 0755 /etc/apt/keyrings
    opDo eval "curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/hashicorp.gpg"
    opDo sudo chmod go+r /etc/apt/keyrings/hashicorp.gpg
    opDo eval "echo \"deb [arch=amd64 signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main\" | sudo tee /etc/apt/sources.list.d/hashicorp.list > /dev/null"
    opDo sudo apt-get update
}


item_packer_addRepo () {
  distFamilyGenerationHookRun binsPrep_packer_addRepo
}

binsPrep_packer_addRepo_DEFAULT_DEFAULT () {
    mmaThisPkgName="packer_addRepo"
    mmaPkgDebianName="${mmaThisPkgName}"
    mmaPkgDebianMethod="custom"  #  or "apt" no need for customInstallScript but with binsPrep_installPostHook

    function customInstallScript {
        opDo vis_repositoryAdd
    }
}


####+BEGIN: bx:dblock:bash:end-of-file :type "basic"
# {{{ DBLOCK-end-of-file
#local variables:
#major-mode: sh-mode
#fill-column: 90
# end:
# }}} DBLOCK-end-of-file
####+END:

