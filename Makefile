ubu = `lsb_release -cs`
ubuLong = noble

current: upgrade

## Some ubuntu requirement thing that I should understand better
pro:
	sudo pro attach C13uAy7aezsNGtHb5hT2vHp3wYgviJ
	sudo pro disable livepatch

-include target.mk
Ignore = target.mk

# -include makestuff/perl.def

vim_session:
	bash -ic "vmt"

######################################################################

Ignore += dump.txt

######################################################################

## 2026 upgrade

## Stuff the upgrade to resolute (26.04) dropped; apt directly because old .apt stamps are still lying around
upgrade26:
	sudo apt-get install -y xinput imagemagick

audio26: libsox-fmt-pulse.apt
utils26: evince.apt

## Re-enable CRAN and r2u (disabled by the upgrade) on the new codename, then get R back
## CRAN key fetched fresh because the old one was apt-key'd into legacy trusted.gpg
Ignore += cran26.update
cran26.update:
	wget -qO- https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc | sudo tee /etc/apt/trusted.gpg.d/cran_ubuntu_key.asc > /dev/null
	sudo sed -i -e 's/^Suites: noble/Suites: $(shell lsb_release -cs)/' -e 's/^Enabled: no/Enabled: yes/' \
		/etc/apt/sources.list.d/archive_uri-https_cloud_r-project_org_bin_linux_ubuntu-noble.sources \
		/etc/apt/sources.list.d/cranapt.sources
	sudo apt-get update && touch $@

R26: cran26.update
	sudo apt-get install -y r-base-core r-base-dev

## r2u needs a pin, or apt mixes in Ubuntu's own r-cran-* builds (higher version strings, built for the previous R) and refuses
/etc/apt/preferences.d/99cranapt:
	printf 'Package: *\nPin: release o=CRAN-Apt Project\nPin: release l=CRAN-Apt Packages\nPin-Priority: 700\n' | sudo tee $@

## Top-level r-cran packages removed before the 26 upgrade (2026 Oct 12), recovered from /var/log/apt/history.log
## Gone from r2u: broomextra ggdark ggmosaic ggstream
Sources += r26.pkgs
R26pkgs: r26.pkgs /etc/apt/preferences.d/99cranapt
	sudo apt-get install -y $(addprefix r-cran-,$(shell cat r26.pkgs))

## Then: make Rlibsplit, log out and in,
R26follow: updateR Rbioc Rgithub
	$(RM) *.cran
## make rdefault

## `make R26pkgs`, then delete the stale `boot codetools foreign mgcv rpart` folders from `/usr/lib/R/site-library`, then `make updateR Rbioc Rgithub`. macpan2 (from r-universe) and your own local packages (shellpipes, varpred and so on) you'll still reinstall by hand.

R26clean.fiVe: 
	cd /usr/lib/R/site-library && sudo rm -fr boot codetools foreign mgcv rpart

R26other: codetools.cran

######################################################################

## Do a new install in some sort of temporary directory; you'll be building 
## screens and then moving it to ~

## New install 2022 Oct 22 (Sat)
## Freshening fiVe

## siX 2023 Jul 16 (Sun)
## secure boot password: txRP0_113
## secure boot password: txRPO_113 ????
## Add third party but not update automatically
## update and reboot

# Terminal
# * disable F10 (general) and F11 (shortcuts, use backsapce)
# * fonts (tango dark 22 for V; solarized light 22 for Te)

## Most apt rules won't work after upgrade unless you delete the old targets or something (upgrade craziness 2024 Sep 01 (Sun))
first: git.apt make.apt screen.apt gdebi.apt vim-gtk3.apt
## Install chrome (to make first connection with git).

## fn-esc to toggle function-key row

## Clone dushoff/tech and make 
## linux_config and linux_setup
## make relink from linux_config
## Make a tiny screen with these two manually

tcsh: tcsh.apt
	touch ~/.laliases

blocal.ubuntu:
	cd ~ && ln -fs .blocal.ubuntu ~/.blocal

## RUN THIS IN A SEPARATE TERMINAL
startDropbox: nautilus-dropbox.apt
	dropbox start -i
## ls ~/Dropbox

## First get a new github token and put it in dump.txt
## How??
## Configure github
github.user:
	git config --global user.email "dushoff@mcmaster.ca"
	git config --global user.name "Jonathan Dushoff"
	git config --global pull.rebase false

## gh tool; needs 2FA
gh.auth: gh.apt
	gh auth login

## Phony target for makestuff Ignore setup; probably could point here to a real target
## ignore.config:

~/screens:
	ls screens || git clone https://github.com/dushoff/screens
	mv screens ~

## Do an hstore loop until credentials are saved
## make pullall a few times
## make use_ssh in the Bicko directory if that's still a thing

windowU: xdotool.apt wmctrl.apt

## make main.load from linux_config

textaid: coffeescript.npm text-aid-too.npm

## Sync and start real session

## Remember to page-ify things (DAIDD pages, notebook?)

## Change ghostscript none to (read|write) /etc/ImageMagick-6/policy.xml
magick: imagemagick-6.q16.apt
	sudo gvim /etc/Im*/policy.xml

######################################################################

# install audio tools
audio: sox.apt pulseaudio-utils.apt

## Voice stuff
## whisper.cpp.small.en.model: 

## whisper.md:
whisper.cpp: | cmake.apt
	git clone https://github.com/ggerganov/whisper.cpp

Ignore += whisper.cpp/
## whisper.cpp.small.en.model: 
Ignore += whisper.cpp.*.model
whisper.cpp.%.model: | whisper.cpp
	cd $| && $(MAKE)
	cd $| && bash ./models/download-ggml-model.sh $* 
	$(touch)

whisper.clean: | whisper.cpp
	cd $| && git clean -fdx && git pull
	- $(RM) whisper*.model

## ./whisper.cpp/whisper-cli -m ~/whisper.cpp/models/ggml-small.en.bin

######################################################################

pix: vlc.apt feh.apt

######################################################################

## six stuck advice 2024 May 22 (Wed)

## sudo apt clean && sudo apt update && sudo apt upgrade

## sudo dpkg --configure -a && sudo apt-get -f install

dpconf:
	sudo dpkg --configure -a

firmCheck:
	sudo fwupdmgr refresh
	sudo fwupdmgr get-updates

firmUp:
	sudo fwupdmgr update

firmStat:
	fwupdmgr get-devices

######################################################################

## Extras 2022 Oct 26 (Wed)

jekyll.gem: bundler.gem ruby-bundler.apt
ruby-bundler.apt: build-essential.apt ruby.apt ruby-dev.apt
## There are different bundles and a lot of mess
## sudo mv /usr/local/bin/bundle /usr/local/bin/bundle-3.0 ##

utils: latexdiff.apt rename.apt pdfgrep.apt pdftk.apt inkscape.apt xmldiff.apt

photo: libimage-exiftool-perl.apt

## pdfroff in bash asks for groff to be installed, but it can't be
## groff itself is here (provided by what package?)
## Seems fixed? 2025 Jan 24 (Fri)
confused: groff.apt

## fastmouse
## xkbset.apt:

## vpn

# vpn alias should already exist (use it for location guidance)
# Download latest tgz from internet
# go to vpn subdirectory (where license is) and sudo ./vpn_install<tab>
# Run vpn and type (first time) connect to sslvpn.mcmaster.ca

######################################################################

### 2023 Jul 16 (Sun)

weird_packages:
	sudo apt remove gjs gnome-remote-desktop libgjs0g

######################################################################

## Upgrade 
## up26.md

release:
	lsb_release -a

update:
	sudo apt-get update

upgrade: update
	sudo apt-get -y upgrade
	sudo apt-get autoremove

upgrade_fix:
	sudo apt install --fix-missing

## apt-get untested
dist-upgrade: upgrade
	sudo apt full-upgrade
	sudo apt autoremove

release-upgrade: dist-upgrade
	sudo do-release-upgrade

release.all:
	sudo sed -i 's/Prompt=lts/Prompt=normal/g' /etc/update-manager/release-upgrades

## /etc/update-manager/release-upgrades

######################################################################

## Confused advice from claude

Sources += rpkg.complain.txt
## rpkg.complain.txt

# 1. Record what you have (manually installed r-cran/r-bioc packages)
## apt-mark showmanual | grep -E '^r-(cran|bioc)-' > ~/r-pkgs.txt ##

## DETOUR?
# Check which ones actually come from CRAN/r2u rather than Ubuntu
## apt list --installed 2>/dev/null | grep -E '^r-cran-'
## apt policy r-cran-<somepackage>    # look at the origin of the installed version
## ubuntu-support-status --show-unsupported

# 2. Remove them (and r-base if it's the CRAN build)
## sudo apt remove $(cat rpkg.complain.txt)

# 3. Upgrade
## sudo do-release-upgrade

# 4. After the upgrade, update the CRAN line in /etc/apt/sources.list.d/
#    to the new codename (the CRAN repo can lag a bit after a release),
#    then reinstall
## sudo apt install $(cat ~/r-pkgs.txt)

######################################################################

## Rutter ppa etc. seems superseded.
## https://cloud.r-project.org/bin/linux/ubuntu/#install-r
Ignore += rproject.add
rproject.add:
	sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys E298A3A825C0D65DFD57CBB651716619E084DAB9
	sudo add-apt-repository "deb https://cloud.r-project.org/bin/linux/ubuntu $(ubu)-cran40/"
	## sudo add-apt-repository "deb https://cloud.r-project.org/bin/linux/ubuntu jammy-cran40/"
	touch $@
	sudo apt update

rprog: rproject.add r-base-core.apt r-base-dev.apt

shiny: shiny.cran rhandsontable.cran rsconnect.cran

amy: forestplot.rsource gt.rsource

######################################################################

## Trying to patch sources.list?

Sources += $(wildcard *.sources)
Sources += $(wildcard *.md)

## found.sources is what I found on siX when it was working strangely
## mantic.sources is copied from https://www.veeble.org/kb/sources-list-file-urls-ubuntu/

Ignore += ubuntu_version

## mantic.sourcelist:
%.sourcelist:
	sudo mv /etc/apt/sources.list /etc/apt/sources.list.bak
	sudo cp $*.sources /etc/apt/sources.list

######################################################################

## r2u new hotness 2022 Oct 03 (Mon)
## https://github.com/eddelbuettel/r2u

r2u.update: /etc/apt/trusted.gpg.d/cranapt_key.asc /etc/apt/sources.list.d/cranapt.list
	sudo apt-get update

Ignore += wget-log
/etc/apt/trusted.gpg.d/cranapt_key.asc: wget.apt
	sudo wget -q -O- https://eddelbuettel.github.io/r2u/assets/dirk_eddelbuettel_key.asc | sudo tee -a $@

## This did not work with an intermediate upgrade (non- LTS ubu)
/etc/apt/sources.list.d/cranapt.list: /etc/apt/trusted.gpg.d/cranapt_key.asc
	sudo echo "deb [arch=amd64] https://dirk.eddelbuettel.com/cranapt $(ubu) main" | sudo tee -a $@

######################################################################

## r updates and paths

R ?= /usr/bin/R
RREPO ?= https://cloud.r-project.org
RLIB ?= /usr/lib
RFORGE ?= http://R-Forge.R-project.org

## Two site libraries (the Debian design): apt (r2u) owns RAPT, R installs into RLOCAL (group staff)
## R searches RLOCAL first, so these rules only ever update RLOCAL
RAPT = /usr/lib/R/site-library
RLOCAL = /usr/local/lib/R/site-library

updateR:
	 echo 'update.packages(lib.loc = "$(RLOCAL)", repos = "$(RREPO)", ask=FALSE, checkBuilt=TRUE)' | $(R) --vanilla

Rbioc:
	echo 'BiocManager::install(ask=FALSE, update=TRUE, lib="$(RLOCAL)")' | $(R) --vanilla

## Reinstall whatever is installed from github, using the repo info remotes stored at install time
Rgithub: | remotes.cran
	echo 'ip <- installed.packages(fields=c("RemoteType", "RemoteUsername", "RemoteRepo")); g <- ip[ip[,"RemoteType"] %in% "github",,drop=FALSE]; remotes::install_github(paste0(g[,"RemoteUsername"], "/", g[,"RemoteRepo"]), upgrade="never", force=TRUE, lib="$(RLOCAL)")' | $(R) --vanilla

## Undo the old Rlibcombine merge (2026 Oct 17): RLOCAL had been a symlink to RAPT, and RAPT world-writable
## Packages in RAPT that no r-cran-/r-bioc- package owns move to RLOCAL; safe to rerun
## Log out and back in after the first run (staff membership)
Rlibsplit:
	if [ -L $(RLOCAL) ]; then sudo rm $(RLOCAL); fi
	sudo mkdir -p $(RLOCAL)
	dpkg-query -W -f '$${Package} $${Status}\n' 'r-cran-*' 'r-bioc-*' 2>/dev/null | grep 'ok installed' | cut -d' ' -f1 | sed 's/^r-[a-z]*-//' > apt.rpkgs
	for d in $(RAPT)/*; do \
		p=`basename $$d | tr '[:upper:]' '[:lower:]'`; \
		grep -qx "$$p" apt.rpkgs || sudo mv -T $$d $(RLOCAL)/`basename $$d`; \
	done
	sudo chmod -R go-w $(RAPT)
	sudo chown -R root:staff $(RLOCAL)
	sudo chmod -R g+wX $(RLOCAL)
	sudo find $(RLOCAL) -type d -exec chmod g+s {} +
	sudo adduser $(USER) staff
Ignore += apt.rpkgs

######################################################################

Ignore += *.cran
%.cran:
	sudo apt-get install -y ` echo r-cran-$* | tr '[:upper:]' '[:lower:]' ` && touch $@

rdefault: bbmle.cran bsts.cran cairo.cran caret.cran cowplot.cran date.cran devtools.cran directlabels.cran effects.cran egg.cran emdbook.cran emmeans.cran epiestim.cran expss.cran factominer.cran ggdark.cran ggpubr.cran ggrepel.cran ggtext.cran ggthemes.cran glmmtmb.cran haven.cran kableextra.cran kdensity.cran latex2exp.cran lmperm.cran logitnorm.cran margins.cran matlib.cran memoise.cran openxlsx.cran performance.cran r2jags.cran remotes.cran rjags.cran rootsolve.cran rstan.cran splitstackshape.cran survivalroc.cran table1.cran tidyverse.cran tikzdevice.cran vgam.cran asymptor.cran rticles.cran

## 24.04 upgrade broke the STS-release computer's tidyverse
## solved by installing stringi.rsource (then stringr.rsource, less clear this one was necessary)

distributions: invgamma.cran

performance.cran: see.cran

dependency_updates: glmmTMB.rsource.rmk

bio1: ape.cran

rubella: kdensity.cran ggpmisc.cran flextable.cran

currentPack: EpiEstim.cran ordinal.cran furrr.cran bayesplot.cran

glasgow: RPostgres.cran

papst: yaml.cran rmarkdown.cran tidyquant.rsource
mmed: DAAG.cran epiDisplay.cran
## remotes::install_github("mac-theobio/McMasterPandemic@0271eddb1a")

## McMasterPandemic.rgit.rmk:
McMasterPandemic.rgit: gituser=mac-theobio
## McMasterPandemic.rgit: gbranch=@0271eddb1a

lme4.rgit: gituser=lme4

poser.rgit: gituser=RowanDurrant

## branch stuff only!!
macpan2.rgit: gituser=canmod
macpan2.rgit: gbranch=@abs_inoutflow
## macpan2.rgit.rmk:

agronah: truncnorm.cran BiocManager.cran truncdist.cran DESeq2.bioconductor here.cran metR.cran sn.cran

mixing: socialmixr.cran

wz: anytime.cran gganimate.cran mapview.cran maptools.cran
roswell: RTMB.cran tinyplot.cran heap.cran
zhao_resting: DPQ.cran Rmpfr.cran 
zhao: rim.rgit rentrez.cran cbinom.cran xfun.cran RcppClock.cran
bolker: merTools.cran rbenchmark.cran optparse.cran sf.cran tmap.cran
powertargets: owenQ.cran
plague: tinytest.cran tinysnapshot.cran odin.cran
odin.cran: dde.cran
hutch: easyPubMed.rgit
haoyu: mvabund.cran
yuyang: gsl.cran tidyverse.cran ggrastr.cran biscale.cran cowplot.cran future.cran progressr.cran furrr.cran

## rim.cran

easyPubMed.rgit: gituser=dami82
## rim.cran

rim.rgit: gituser=rcst

DESeq2.bioconductor: RCurl.cran

######################################################################

rabies: ggforce.cran poisNor.cran lcmix.rforge

######################################################################

## What is up with sf??
## sudo apt-get install libgdal-dev gdal-bin libproj15 libproj19 libproj-dev

## 2025 Feb 17 (Mon) I needed rsource on Te, but not sure whether that's because of history
sf.cran: libgdal-dev.apt
sf.rsource: libgdal-dev.apt

## May be not needed
## sp.rsource:
## rgdal does not exist anymore
## rgdal.cran:

ferguson: openxlsx2.cran raster.cran sf.rsource

######################################################################

lcmix.rforge: nnls.cran R.methodsS3.cran

1M: docx.python3

## fuzzyjoin allows ugly data processiong
azadeh: fuzzyjoin.cran ggh4x.cran

dataviz: huxtable.cran GGally.cran geomtextpath.cran gridBase.cran geogrid.cran
varpred: brms.cran rstanarm.cran patchwork.cran
qmee: tinyplot.cran ratdat.cran dotwhisker.rsource see.cran equatiomatic.rsource gllvm.cran skimr.cran ordinalsim.rgit sure.cran geomorph.cran pwr.cran ggExtra.cran
qmee24: mlmRev.cran DHARMa.cran MCMCglmm.rsource.rmk coin.cran lmPerm.cran ape.cran sjPlot.cran gtools.cran ggbeeswarm.cran blme.cran tidybayes.cran ggrastr.cran ggally.cran

statphil: HDInterval.cran

qmee_students: lavaan.cran lmerTest.cran psych.cran respR.cran irr.cran gganimate.cran showtext.cran ggiraph.cran fromhere.cran ggiraph.cran
qmee_students_old: unmarked.cran randomForest.cran pacman.cran EnvStats.cran lsr.cran coefplot.cran qqplotr.cran

ggiraph.cran: gdtools.cran

us: janitor.cran

######################################################################

## git lfs; make gitlfs on the machine and then do a thing
## I have a recipe that goes under pullup, but I'm worried when it might not play well with other pullup stuff...
## pullup: ; git lfs fetch

Ignore += *.bashinstall
%.bashinstall: cache/%
	sudo bash < $<

cache/lfs.deb.sh:
	curl -o $@ https://packagecloud.io/install/repositories/github/git-lfs/script.deb.sh

gitlfs: lfs.deb.sh.bashinstall git-lfs.apt
	git lfs install

######################################################################

toshi: lamW.cran
chyun: gdata.cran RVAideMemoire.cran ggfortify.cran ordinal.cran

gharouni: fda.cran roahd.cran

mmdcl: furniture.cran table1.cran

macpan: pomp.cran Hmisc.cran DEoptim.cran deSolve.cran diagram.cran fastmatrix.cran semver.cran doParallel.cran tmbstan.cran Rgraphviz.bioconductor

bolton: varhandle.cran MLmetrics.cran

## r from source
## Default: dependencies=c("Depends", "Imports", "LinkingTo")
Ignore += *.rsource
%.rsource:
	 $(rsource_r)
rsource_r = echo 'install.packages("$*", repos = "$(RREPO)")' | $(R) --vanilla && touch $*.rsource

Ignore += *.rforge
%.rforge:
	 $(rforge_r)
rforge_r = echo 'install.packages("$*", repos = "$(RFORGE)")' | $(R) --vanilla && touch $@

######################################################################

## Stan hacking from Ben 2023 Aug 11 (Fri)

## Didn't work, but maybe go back to it

## install_github until the weird flag thing is fixed
## this is not currently helping, but I can't be bothered to find the standard way
cmdstanr.rgit: gituser=stan-dev

## Use cmdstanr to install cmdstan
Sources += cmdstan.R
cmdstan.Rout: cmdstan.R cmdstanr.rgit
	$(pipeR)

######################################################################

## Rethinking

rethinking@slim.rgit: gituser=rmcelreath
rethinking@slim.rgit: coda.cran mvtnorm.cran loo.cran dagitty.cran

######################################################################

## R dependencies

## bugfix, or something 2022 Nov 06 (Sun) (email with park from Jan)
tikzDevice.rsource: cairo.cran

######################################################################

## bioconductor

Ignore += *.bioconductor
%.bioconductor: BiocManager.cran
	echo 'BiocManager::install("$*")' | $(R) --vanilla > $@

######################################################################

## rgithub

Ignore += *.rgit

gforce = FALSE
%.rgit: | remotes.cran
	echo 'library(remotes); install_github("$(gituser)/$*$(gbranch)", force=$(gforce))' | $(R) --vanilla && touch $@

######################################################################

## Work on this!
## Maybe can use .prevfile-style logic to generalize

Ignore += *.universe

######################################################################

universes: macpan2.canmod.universe iidda.canmod.universe iidda.api.canmod.universe iidda.analysis.canmod.universe

macpan2: macpan2.canmod.universe.rmk
iidda: iidda.canmod.universe iidda.api.canmod.universe iidda.analysis.canmod.universe
candid: ggraph.cran tidygraph.cran iidda

3SA: AICcmodavg.cran colorblindcheck.cran

ggraph.cran: igraph.cran

%.canmod.universe: 
	echo 'repos = c("https://canmod.r-universe.dev", "https://cloud.r-project.org"); install.packages("$*", repos = repos)' | \
	$(R) --vanilla && touch $@

######################################################################

tokens: usethis.cran gitcreds.cran

odin: odin2.rgit monty.rgit dust.rgit posterior.cran
odin2.rgit monty.rgit dust.rgit: gituser=mrc-ide

glmnetpostsurv.rgit: gituser=cygubicko
satpred.rgit: gituser=cygubicko
satpred.rgit: gforce=TRUE
satpred.rgit: gbm.cran glmnetpostsurv.rgit pec.cran survivalmodels.cran

## epigrowthfit.rsource: 
## epigrowthfit.cran: not working yet 2024 Apr 25 (Thu)
burnout.rgit epigrowthfit.rgit: gituser=davidearn
epigrowthfit.rgit: gforce=TRUE
burnout.rgit: gsl.cran

## Did not resolve the dependency problem 2024 May 25 (Sat)
burnout.bb.rgit:
	echo 'library(remotes); install_github("davidearn/burnout", force=FALSE, repos = c(CRAN="https://cloud.r-project.org"))' \
	| $(R) --vanilla && touch $@

fitode.cran:

datadrivencv.rgit: gituser=nstrayer

systemfonts.rgit: gituser=r-lib

d3scatter.rgit: gituser=jcheng5

shellpipes.rgit: gituser=dushoff

rRlinks.rgit: gituser=mac-theobio

ungeviz.rgit: gituser=wilkelab
colorblindr.rgit: gituser=clauswilke

streamgraph.rgit: gituser=hrbrmstr

cividis.rgit: gituser=marcosci

ggpubfigs.rgit: gituser=JLSteenwyk

ggstance.rgit: gituser=lionel-

######################################################################

ggplotFL.rsource: REPO = http://flr-project.org/R

######################################################################
## Work on modularizing

# Bolker packages
broom.mixed.rgit bbmle.rgit bio3ss3.rgit fitsir.rgit ordinalsim.rgit: gituser=bbolker

knitr.rgit: gituser=yihui

learning: caret.cran rpart.cran

######################################################################

## There is apparently no elegant way to do this
ici3d-pkg.rgit: gituser=ICI3D
ici3d-pkg.rgit: gforce=TRUE

######################################################################

## Tex

texnew: texlive-full.apt

texall: texlive.apt texlive-bibtex-extra.apt texlive-fonts-extra.apt texlive-humanities.apt texlive-latex-extra.apt texlive-science.apt texlive-publishers.apt texlive-extra-utils.apt texlive-xetex.apt biber.apt texinfo.apt latex-cjk-all.apt texlive-font-utils.apt

######################################################################

## Using debinstall for pandoc for now because of polyfill problem
## pandoc.debinstall: cache/pandoc.deb
pandoc.debinstall: | python3-pip.apt
pandoc: pandoc.apt python3-pip.apt

## .pip stuff has been invalidated on some machines
## Use python3-foo.apt instead there.
## .pip stuff not working at all, apparently! At least on six
## pandoc [[investigpandoc-citeproc.apt ate]]
## 2023 Jul 18 (Tue) pandoc-citeproc.apt is defunct; probably notes somewhere about what tc call
python3-pip.apt: python-is-python3.apt 

%.pip: python3-pip.apt
	pip install $*

## python3-pypinyin.apt:

## pandoc-xnos.pip: Don't use here
## pandoc-xnos.python3: Not available 2025 Nov 23 (Sun)
## pandoc-crossref.python: Not available 2025 Nov 23 (Sun)

# Test elsewhere than six 2025 Jan 06 (Mon)
# biopython.python3:

## These are not managed by debian and I would need a virtual environment.
## python3-pubmed_pdf_downloader.apt
## python-pubmed_pdf_downloader.apt
## python-doi2pdf.apt

######################################################################

## Use a resource directory for debs, bins, etc.

######################################################################

## Sound recorder

## With screen capture
## kazam under random works OK, but only when display magnification is set to 1

## Pulling from Avenue (good luck!)
## yt-dlp.apt:

######################################################################

## pdf PDF viewer
## evince is the default, but cannot open certain docs

## This acts really weird on the weird doc
gv.apt:

## This looks similar to evince
## The new default is Papers 2026 Oct 18 (Sun)
## Stick with evince for now
zathura.apt:

######################################################################

## Does okular allow us to get around some adobe reader problems?

readers: okular.apt xpdf.apt

## Avoid? 2022 Oct 23 (Sun)
## Is this what made the fiVe glitchy?
Ignore += *.snap
%.snap:
	sudo snap install $* && touch $@

## wine and snap! Help!! Surprisingly bad even given expectation
## see also adobe below -- but for how much longer?
acrordrdc.snap:

## julia.snap: some sort of tech issue here; install from tar

######################################################################

## Changing cloud to cache 2026 Aug 27 (Thu)
## de-mirrored; it's slow when travelling and nothing that really needs to be kept
## If you need cloud back, change the current cloud to cache or something
Ignore += cache cloud
## mirrors += cloud

## 2024 Nov 04 (Mon) with Rowan; expanded this
## cache/iqtree.tgz:
## Manually link to ~/bin
iqtree:
	cd ~/bin && ln -s $(CURDIR)/cache/*/bin/iqtree2 iqtree

acroread_prereqs: libxml2.i386 libcanberra-gtk-module.i386 gtk2-engines-murrine.i386 libatk-adaptor.i386 libgdk-pixbuf-xlib-2.0-0.i386 

Ignore += acroread.install
acroread.install: cache/adobe.deb acroread_prereqs
	sudo dpkg -i $< > $@

######################################################################

## What to do with debs? 2025 Sep 05 (Fri)
## Under mirror paradigm, should put them in cache/ with specific names.
## They can be dependencies, and we can touch?

## I have installed debs with: apt, apt-get, dpkg gdebi …

Sources += olddeb.mk

######################################################################

## deb strategy. Save to local cache/
## Try .debinstall (tries to be automatic), 
## then .pkginstall (lower level),
## then .pkginstall with manual dependencies

## Sync and install before downloading; maybe you have a new cloud version already; not obvious this is actually better, though, just downloading from elsewhere 🙂
## cache/chrome.deb.rmk: 
## chrome.pkginstall:
cache/chrome.deb: | cache
	wget -O $@ https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

## rstudio: Manually download a deb from https://docs.posit.co/ide/user/#direct-downloads-open-source
rstudio.debinstall: cache/rstudio.deb

## webex.debinstall: cache/webex.deb

Ignore += *.debinstall
%.debinstall: cache/%.deb | gdebi.apt
	sudo gdebi $<
	$(touch)

## zoom.debinstall: cache/zoom.deb

Ignore += *.pkginstall
%.pkginstall: cache/%.deb
	sudo dpkg -i $<
	$(touch)

## cache/pandoc.deb.rmk:
cache/pandoc.deb: | cache
	wget -O $@ https://github.com/jgm/pandoc/releases/download/3.10/pandoc-3.10-1-amd64.deb

pandoc.install: cache/pandoc.deb pandoc.pkginstall ;

## https://quarto.org/docs/get-started/
quarto.install: cache/quarto.deb quarto.pkginstall ;

######################################################################

## Randomly adding stuff (when?)

random: pdftk-java.apt docker.apt gcalcli.apt dconf-editor.apt kazam.apt heif-gdk-pixbuf.apt apt-file.apt perl-doc.apt graphviz.apt xournal.apt okular.apt

## HEIC pictures can be opened after heif… is installed. The first time, you may need to right click the picture and select Other Application/Image Viewer.

makefile2graph:
	cd ~/screens/code && $(MAKE) $@
	cd ~/screens/code/$@ && $(MAKE)
	sudo $(CP) ~/screens/code/$@/$@ /usr/bin
	sudo cp -r ~/screens/code/$@/make2graph /usr/bin

######################################################################

## dpkg -l | grep xss-lock ##

## i3

i3: i3.apt rofi.apt thunar.apt
i3av: pavucontrol.apt brightnessctl.apt redshift.apt
i3extra: alacritty.apt zathura.apt tmux.apt heif-gdk-pixbuf.apt avahi-utils.apt libinput-tools.apt evtest.apt

brightnessctl.apt: video.group
video.group:
	sudo usermod -aG video ${USER}

i3ipc.python3:

## Not necessarily on every computer, see the config directory
~/.config/alacritty/themes:
	mkdir -p ~/.config/alacritty/
	git clone https://github.com/alacritty/alacritty-theme ~/.config/alacritty/themes

mimes:
	xdg-mime default feh.desktop image/jpeg image/png image/webp image/gif image/heif image/heic
	## xdg-mime default org.gnome.eog.desktop image/jpeg image/png image/webp image/gif image/heif image/heic
	xdg-mime default vim.desktop text/plain
	xdg-mime default firefox.desktop x-scheme-handler/http x-scheme-handler/https text/html
	xdg-mime default thunar.desktop inode/directory
	## xdg-mime default org.pwmt.zathura.desktop application/pdf
	xdg-mime default org.gnome.Evince.desktop application/pdf

## screen management
autoxrandr.apt:

######################################################################

## feh.ldesk: feh.desktop ~/.local/share/applications/feh.desktop

deskapps = ~/.local/share/applications
$(deskapps):
	$(mkdir)

Sources += $(wildcard *.desktop)
Ignore += *.ldesk
.PRECIOUS: $(deskapps)/%.desktop
$(deskapps)/%.desktop: %.desktop | $(deskapps)
	$(copy)

%.ldesk: $(deskapps)/%.desktop
	update-desktop-database $(deskapps)

## power problem

powerProb: nvme-cli.apt

######################################################################

## Claude code
## curl -fsSL https://claude.ai/install.sh | bash ##
## Chose light/friendly mode. Use /theme to mess around

######################################################################

## Fonts

## Interactive: sudo apt install msttcorefonts

######################################################################

## Things added since 2022 Oct 05 (Wed)

newapt: gnome-screenshot.apt libjs-mathjax.apt maxima.apt maxima-doc.apt cups-pdf.apt

## https://askubuntu.com/questions/1403994/how-to-change-the-default-screenshot-folder-in-gnome-42

thishaschanged: audio-recorder.apt 

record: simplescreenrecorder.apt

######################################################################

# lpr print to file

######################################################################

audio-recorder.apt: audio-recorder.pparepo

## 2022 Sep 10 (Sat) clean, don't install, after upgrade
totem.apt:
totem.clean: 
	$(RMR) ~/.cache/gstreamer-1.0

restrict: ubuntu-restricted-extras.aptrec ubuntu-restricted-addons.aptrec

## There is also bad, and ugly (worse) !
gstream: gstreamer1.0-plugins-good.apt gstreamer1.0-plugins-base.apt
## Working on docker setup
## snap vs install vs deb download
## install is probably best, but I just did snap on Te

## DON'T make this as root; it needs to know who you are
docker.groups:
	sudo usermod -aG docker ${USER} && newgrp docker

######################################################################

Ignore += *.apt
.PRECIOUS: %.apt
%.apt:
	sudo apt-get install -y $* && touch $@

Ignore += *.aptrec
%.aptrec: 
	sudo apt-get install --install-recommends  $* && touch $@

Ignore += i386.config
i386.config:
	sudo dpkg --add-architecture i386
	touch $@

Ignore += *.i386
%.i386: i386.config
	sudo apt-get install -y $*:i386 && touch $@

## Absolutely making this up! 2022 Sep 10 (Sat)
Ignore += *.pparepo
%.pparepo:
	sudo add-apt-repository ppa:$*/ppa

%.npm: npm.apt
	sudo npm install -g $*

Ignore += *.gem
%.gem:
	sudo gem install $*
	touch $@

## This does not work; I think it wants a local installation of ruby
%.ugem:
	gem install --user-install $*

######################################################################

## Chromecast

chromecast: chrome-gnome-shell.apt nodejs.apt npm.apt ffmpeg.apt

## https://extensions.gnome.org/extension/1544/cast-to-tv/

######################################################################

## Seafile
## REMOVED from siX in upgrade attempt

/usr/share/keyrings/seafile-keyring.asc:
	sudo wget -O $@ https://linux-clients.seafile.com/seafile.asc

## This tee command seems bizarre JD 2023 Sep 03 (Sun)
## sudo rm /etc/apt/sources.list.d/seafile.list /usr/share/keyrings/seafile-keyring.asc ##
/etc/apt/sources.list.d/seafile.list: /usr/share/keyrings/seafile-keyring.asc
	echo "deb [arch=amd64 signed-by=/usr/share/keyrings/seafile-keyring.asc] https://linux-clients.seafile.com/seafile-deb/$(ubuLong)/ stable main" | sudo tee $@ > /dev/null
	$(MAKE) update || (sudo $(RM) $@ && false)

Ignore += wget-log

seafile-gui.apt: seafile-cli.apt

seafile-cli.apt: /etc/apt/sources.list.d/seafile.list

######################################################################

## Sphinx dictation (disaster)

/home/dushoff/ve_pocketsphinx: python3.10-venv.apt
	python3 -m venv $@

pocketsphinx.install: /home/dushoff/ve_pocketsphinx
	. $</bin/activate
	cd $< && pip install .

######################################################################

## rclone; still scared of snap 2024 Sep 05 (Thu)

## rclone.apt:

## rclone config create name type [key value]* [flags]

Ignore += *.rclone
%.rclone: |rclone.apt
	rclone config create $* $(conf) --all
	$(touch)

macdrive_root.rclone: conf = seafile url https://macdrive.mcmaster.ca user dushoff@mcmaster.ca

cloudmirror.rclone: conf = seafile url https://macdrive.mcmaster.ca user dushoff@mcmaster.ca library cloud

## Enter client secret from exons; may sometimes need to validate again with an obtained code??
gdrive.rclone: conf = drive user jdushoff scope drive client_id 183900942480-u82gn1bsog959agdm43rm9p9d9em9lqq.apps.googleusercontent.com

gphoto.rclone: conf = google\ photos user jdushoff scope drive client_id 183900942480-u82gn1bsog959agdm43rm9p9d9em9lqq.apps.googleusercontent.com

## sudo apt install rclone
## rclone config create dropbox dropbox user dushoff
dropbox.rclone: |rclone.apt
	rclone config create dropbox dropbox user dushoff
	$(touch)

oneDrive.rclone: conf = onedrive

######################################################################

## Following instructions, not super-clear why
inotify.config:
	echo fs.inotify.max_user_watches=500000 | sudo tee -a /etc/sysctl.conf; sudo sysctl -p 

######################################################################

## flatpak 2024 Sep 02 (Mon)
## I don't even understand snap yet!!
## https://www.omgubuntu.co.uk/how-to-install-flatpak-on-ubuntu

flatpak: flatpak.apt
	flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

######################################################################

## The only big problem with following these directions was needing to add more oauth syntax to .pinerc

alpine: alpine.apt

Ignore += alpine.local

######################################################################

aerc: aerc.apt

## https://oren.github.io/articles/text-based-gmail/

## https://www.maths.tcd.ie/~fionn/misc/aerc/

Ignore += auth-source-xoauth2
auth-source-xoauth2:
	git clone https://github.com/ccrusius/auth-source-xoauth2.git

## Install emacs first, not via vim!
## This whole thing choked on go.dev, which seems like another big project
## Try another time
## cache/go.tgz
auth-source-xoauth2/oauth: auth-source-xoauth2
	cd $< && $(MAKE)

## Did not work with or without .dance stuff
## Also does not work with desktop app
## https://tilde.club/~djhsu/aerc-gmail-oauth2.html
cache/oauth2.py:
	wget -O $@ "https://raw.githubusercontent.com/google/gmail-oauth2-tools/refs/heads/master/python/oauth2.py"
Ignore += aerc.mk
-include aerc.mk
python_auth: user=jdushoff@gmail.com
python_auth: cache/oauth2.py
	python $< --generate_oauth2_token --user=$(user) --client_id=$(client_id) --client_secret=$(client_secret)

## Also did not work 2025 Jan 19 (Sun) (using app password)
## EDIT ~/.config/aerc/accounts.conf

######################################################################

## Rendering

## These both need extra mathjax help somehow
## grip.pipx: 
## cmark-gfm.apt:

## Install locally with pyvenv
## python-pptx

## pptx2md.pipx:

## markdown-cli-renderer.npm:

######################################################################

## Install package things with .python3:
## Non-package things maybe try pipx?

## SimpleWebSocketServer and neovim etc were a disaster, but pipx seems usually fine
ghost: SimpleWebSocketServer.vpip neovim.vpip vim-plug python-slugify.vpip neovim.apt

######################################################################

## Current python stuff?

%.python3: python3-%.apt ;
%.python: python-%.apt ;

## csvkit.pipx: 
%.pipx: pipx.start
	pipx install $*

pipx.start: | pipx.apt pipx.path
	$(touch)

Ignore += pipx.path
pipx.path:
	pipx ensurepath && $(touch)

Ignore += venv
venv: python3-full.apt
	python3 -m venv $@

%.vpip: venv
	venv/bin/pip install $*

######################################################################

## I might have needed to fiddle my .profile for the second one
vim-plug: curl.apt
	curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
	curl -fLo ~/.local/share/nvim/site/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim ##

## After all this, you need to PlugInstall, GhostInstall, restart nvim

######################################################################

### Makestuff

Sources += Makefile

Ignore += makestuff
msrepo = https://github.com/dushoff

Makefile: makestuff/02.stamp
makestuff/%.stamp:
	- $(RM) makestuff/*.stamp
	(cd makestuff && $(MAKE) pull) || git clone $(msrepo)/makestuff
	touch $@

-include makestuff/os.mk

-include makestuff/pipeR.mk
-include makestuff/mirror.mk

-include makestuff/git.mk
-include makestuff/visual.mk
