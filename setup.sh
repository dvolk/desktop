set -x
set -e

#                   _
#  _ __   __ _  ___| | ____ _  __ _  ___  ___
# | '_ \ / _` |/ __| |/ / _` |/ _` |/ _ \/ __|
# | |_) | (_| | (__|   < (_| | (_| |  __/\__ \
# | .__/ \__,_|\___|_|\_\__,_|\__, |\___||___/
# |_|                         |___/
#

DEBIAN_FRONTEND=readline
export DEBIAN_FRONTEND

sudo apt update
sudo apt -y upgrade

sudo snap refresh

sudo apt -y install etckeeper
sudo etckeeper commit || true

# dev packages
sudo apt -y install build-essential autoconf automake g++ oathtool valgrind cloc cmake cmake-curses-gui strace pkg-config nodejs npm

# container packages
sudo apt -y install docker.io docker-compose libvirt-daemon-system

# image processing packages
sudo apt -y install imagemagick

# archive packages
sudo apt -y install p7zip unace unar unrar unzip zip xz-utils arj lzip lzop rar rzip unalz

# misc packages
sudo apt -y install jq rsync git tmux htop iotop bmon powertop lsof ncdu aria2 bzip2 fzf parallel rdate sqlite3 tig tshark apt-file autojump bc curl dict-gcide dictd ranger smartmontools lshw m4 pwgen sshfs tree ufw w3m lynx wget whois ngrep rtorrent ncompress rpm2cpio ncal expect figlet screenfetch mutt bear

# python dev packages
sudo apt -y install python-is-python3 build-essential python3-pip python3-virtualenv python3-watchdog mypy python3-pylsp python3-pylsp-black python3-pylsp-jsonrpc black python3-pylsp-black python3-isort mypy python3-mypy python3-mypy-extensions python3-flake8 python3-rope python3-tqdm python3-tabulate

# desktop packages
sudo apt -y install gimp emacs osmo kiwix blender rawtherapee feh mpv fbreader zathura zathura-djvu obs-studio virt-manager transmission gthumb gnome-weather gnome-tweaks foliate gnome-epub-thumbnailer dosbox ffmpegthumbnailer innoextract obs-studio

# deps for cataclysmdda
sudo apt -y install libsdl2-gfx-1.0-0 libsdl2-image-2.0-0 libsdl2-mixer-2.0-0 libsdl2-ttf-2.0-0

# obsolete packages
# sudo apt install syncthing cpufrequtils transmission-daemon lnav clamav mutt openvpn tinc xdg-user-dirs screenfetch net-tools aptitude tlp apparmor apparmor-utils apparmor-profiles apparmor-profiles-extra snapd zenity auditd

#                   __ _                       _   _
#   ___ ___  _ __  / _(_) __ _ _   _ _ __ __ _| |_(_) ___  _ __
#  / __/ _ \| '_ \| |_| |/ _` | | | | '__/ _` | __| |/ _ \| '_ \
# | (_| (_) | | | |  _| | (_| | |_| | | | (_| | |_| | (_) | | | |
#  \___\___/|_| |_|_| |_|\__, |\__,_|_|  \__,_|\__|_|\___/|_| |_|
#                        |___/

# bashrc
cat<<'EOF' > .bashrc
[[ $- != *i* ]] && return

export PROMPT_COMMAND='if [ "$(id -u)" -ne 0 ]; then echo "$(date "+%Y-%m-%d.%H:%M:%S") $(pwd) $(history 1)" >> ~/stuff/logs/bash-history-$(date "+%Y-%m-%d").log; fi;'

shopt -s histappend
HISTSIZE=999999
HISTFILESIZE=999999
HISTCONTROL=ignoreboth
HISTIGNORE='ls:cd:pwd:history'

if [ -f /usr/share/autojump/autojump.bash ]; then source /usr/share/autojump/autojump.bash; fi
if [ -f /etc/profile.d/autojump.bash ]; then source /etc/profile.d/autojump.bash; fi

alias h='cat ~/stuff/logs/*-history-* | grep -a'

bind 'set completion-ignore-case on'

alias dev='echo -e "\033]11;#000000\007"' # black term background
alias prod='echo -e "\033]11;#660000\007"' # red term background
alias git2ssh='git remote set-url origin "$(git remote get-url origin | sed -E "s#https?://([^/]+)/#git@\1:#")"' # convert github https remote to ssh
alias q="lxc exec qwentest bash"
alias l='cd /home/ubuntu/.local/share/openspaceprogram'

be() {
  pod=$(kubectl get pods --no-headers -o custom-columns=:metadata.name | fzf)
  container=$(kubectl get pod "$pod" -o jsonpath='{.spec.containers[*].name}' | tr ' ' '\n' | fzf)
  kubectl exec -it "$pod" -c "$container" -- bash
}
kn() {
  ns=$(kubectl get ns --no-headers -o custom-columns=:metadata.name | fzf)
  kubectl config set-context --current --namespace="$ns"
}

# add git info to prompt
source /usr/lib/git-core/git-sh-prompt
export GIT_PS1_SHOWDIRTYSTATE=1
export GIT_PS1_SHOWSTASHSTATE=1
export GIT_PS1_SHOWUNTRACKEDFILES=1
export GIT_PS1_SHOWUPSTREAM="auto"
PS1='\[\e]0;\u@\h: \w\a\]${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\[\033[01;33m\]$(__git_ps1 " (%s)")\[\033[00m\]\$ '
EOF

# ssh config
mkdir -p .ssh
cat<<'EOF' > .ssh/config
Host *
    ControlMaster auto
    ControlPersist 1000h
    ControlPath ~/.ssh/%r@%h:%p

Host eclipse
    Hostname eclipse.oxfordfun.com
    Port 44444
    User ubuntu
    DynamicForward 3128
EOF

# git config
mkdir -p .git
cat<<'EOF' > ~/.git/config
[user]
    email = denis.volk@gmail.com
    name = Denis Volk
[credential]
    helper = store
EOF

# wget config
cat<<'EOF' > ~/.wgetrc
progress = dot:giga
EOF

# tmux config
cat<<'EOF' > ~/.tmux.conf
set -g mouse on
set -g status-bg '#88AACC'
EOF

# flake8 config
cat<<'EOF' > .config/flake8
[flake8]
max-line-length = 90
max-complexity = 10
EOF

# emacs config
mkdir -p .emacs.d
cat<<'EOF' > .emacs.d/init.el
(require 'package)
(add-to-list 'package-archives '("melpa" . "http://melpa.org/packages/") t)
(package-initialize)

(setq package-selected-packages '(lsp-mode yasnippet yasnippet-snippets tree-sitter tree-sitter-langs lsp-treemacs helm-lsp magit diff-hl python-black projectile hydra flycheck company company-quickhelp which-key helm-xref rainbow-delimiters dap-mode yaml-mode json-mode jinja2-mode web-mode nim-mode color-identifiers-mode zoom-window astyle howm))

(when (cl-find-if-not #'package-installed-p package-selected-packages)
  (package-refresh-contents)
  (mapc #'package-install package-selected-packages))

(require 'tree-sitter)
(require 'tree-sitter-langs)

(menu-bar-mode 0)
(tool-bar-mode 0)
(tab-bar-mode 0)
(scroll-bar-mode 0)

(helm-mode)
(which-key-mode)
;;(global-visual-line-mode)
(xterm-mouse-mode)
(show-paren-mode)
(xterm-mouse-mode t)

(require 'helm-xref)
(define-key global-map [remap find-file] #'helm-find-files)
(define-key global-map [remap execute-extended-command] #'helm-M-x)
(define-key global-map [remap switch-to-buffer] #'helm-mini)

(setq gc-cons-threshold (* 100 1024 1024)
      read-process-output-max (* 1024 1024)
      treemacs-space-between-root-nodes nil
      company-idle-delay 0.0
      company-minimum-prefix-length 1
      lsp-headerline-breadcrumb-enable t)

(windmove-default-keybindings)
(setq mouse-autoselect-window t)

(with-eval-after-load 'lsp-mode
  (add-hook 'lsp-mode-hook #'lsp-enable-which-key-integration)
  (yas-global-mode))

(global-set-key (kbd "C-d") 'avy-goto-char-timer)

;;(setq pos-tip-background-color "#000")

(global-set-key [mouse-4] (lambda () (interactive) (scroll-down 10)))
(global-set-key [mouse-5] (lambda () (interactive) (scroll-up 10)))
;;(global-set-key [mouse-8] (lambda () (interactive) (previous-buffer)))
;;(global-set-key [mouse-9] (lambda () (interactive) (next-buffer)))

(add-to-list 'auto-mode-alist '("\\.nf\\'" . groovy-mode))
(add-to-list 'auto-mode-alist '("\\.template\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.j2\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.jinja2\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.html\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.css\\'" . web-mode))

;;(setq pixel-scxroll-precision-large-scroll-height 40.0)
;;(setq pixel-scroll-precision-interpolation-factor 30)

;; Disable lockfiles.
(setq create-lockfiles nil)


(setq-default show-trailing-whitespace nil)
(setq-default indicate-empty-lines t)
(setq-default indicate-buffer-boundaries 'left)

;; Consider a period followed by a single space to be end of sentence.
(setq sentence-end-double-space nil)

;; Use spaces, not tabs, for indentation

(setq-default indent-tabs-mode nil)

;; Display the distance between two tab stops as 4 characters wide.
(setq-default tab-width 4)


;; Indentation setting for various languages.
(setq c-basic-offset 4)
(setq js-indent-level 2)
(setq css-indent-offset 2)

;; Highlight matching pairs of parentheses.
(setq show-paren-delay 0)


(setq
 backup-by-copying t      ; don't clobber symlinks
 backup-directory-alist
 '(("." . "~/.saves/"))    ; don't litter my fs tree
 delete-old-versions t
 kept-new-versions 31
 kept-old-versions 7
 version-control t)       ; use versioned backups

(defun my-before-save-hook ()
  (progn (if (not (string-match ".*makefile.*" (message "%s" major-mode)))
             (untabify (point-min) (point-max)))
         (delete-trailing-whitespace)))
(add-hook 'before-save-hook 'my-before-save-hook)

(setq rust-format-on-save t)

;; Go - lsp-mode
;; Set up before-save hooks to format buffer and add/delete imports.
(defun lsp-go-install-save-hooks ()
  (add-hook 'before-save-hook #'lsp-format-buffer t t)
  (add-hook 'before-save-hook #'lsp-organize-imports t t))
(add-hook 'go-mode-hook #'lsp-go-install-save-hooks)
;; Start LSP Mode and YASnippet mode
(add-hook 'go-mode-hook #'lsp-deferred)

(add-hook 'go-mode-hook #'yas-minor-mode)
(add-hook 'org-mode-hook #'flyspell-mode)

;; prog mode minor modes
(add-hook 'prog-mode-hook #'yas-minor-mode)
(add-hook 'prog-mode-hook #'lsp-deferred)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'diff-hl-mode)
(add-hook 'prog-mode-hook #'diff-hl-margin-mode)
(add-hook 'prog-mode-hook #'diff-hl-flydiff-mode)
(add-hook 'prog-mode-hook #'rainbow-delimiters-mode)
(add-hook 'prog-mode-hook #'company-mode)
(add-hook 'prog-mode-hook #'company-quickhelp-mode)

(setq tool-bar-style 'image)

;; prog mode lang specific
(add-hook 'python-mode-hook #'python-black-on-save-mode)
(add-hook 'python-mode-hook #'tree-sitter-mode)

(add-hook 'nim-mode-hook 'nimsuggest-mode)

(add-hook 'yaml-mode-hook #'display-line-numbers-mode)
(add-hook 'yaml-mode-hook #'diff-hl-mode)
(add-hook 'yaml-mode-hook #'diff-hl-margin-mode)
(add-hook 'yaml-mode-hook #'diff-hl-flydiff-mode)
;;(add-hook 'org-mode-hook #'display-line-numbers-mode)
(add-hook 'org-mode-hook #'diff-hl-mode)
(add-hook 'org-mode-hook #'diff-hl-margin-mode)
(add-hook 'org-mode-hook #'diff-hl-flydiff-mode)


(setq rust-language-server 'rust-analyzer)
;; (setq browse-url-browser-function 'eww-browse-url)
(autoload 'ispell-get-word "ispell")

(global-set-key [f2] 'tab-previous)
(global-set-key [f3] 'tab-next)
(global-set-key [f4] 'switch-to-buffer)
(global-set-key [f5] 'treemacs)
(global-set-key [f7] 'treemacs)
(global-set-key [f6] 'magit)
(global-set-key [f9] 'lsp-find-definition)
(global-set-key [f12] 'color-identifiers-mode)
(global-set-key [(shift f5)] 'elfeed)
(global-set-key [(shift f9)] 'elfeed-update)
(global-set-key [(shift f12)] 'hide-mode-line-mode)
(global-set-key [(shift meta w)] 'delete-region)

(treemacs)
(global-visual-line-mode)
;;(lsp-treemacs-symbols)
;;(lsp-treemacs-errors-list)

;; (setq split-height-threshold nil)
;; (setq split-width-threshold 160)

(setq redisplay-dont-pause t)

;; Miscellaneous options
;(setq major-mode (lambda () ; guess major mode from file name
;                   (unless buffer-file-name
;                     (let ((buffer-file-name (buffer-name)))
;                       (set-auto-mode)))))


(setq inhibit-startup-screen t)
; (setq confirm-kill-emacs #'yes-or-no-p)
(setq window-resize-pixelwise t)
(setq frame-resize-pixelwise t)

(save-place-mode t)
(savehist-mode t)
(recentf-mode t)

(setq custom-file "~/.emacs.d/custom.el")
(load-file custom-file)

(with-eval-after-load 'treemacs
  (define-key treemacs-mode-map [mouse-1] #'treemacs-single-click-expand-action))

(require 'zoom-window)
(global-set-key (kbd "C-x C-z") 'zoom-window-zoom)

(org-babel-do-load-languages
 'org-babel-load-languages
 '((python . t)))

(add-hook 'c++-mode-hook
          (lambda ()
            (add-hook 'before-save-hook 'artistic-style-buffer nil 'local)))

;; remove lsp headerline/breadcrumbs
(setq lsp-headerline-breadcrumb-enable nil)
(remove-hook 'lsp-configure-hook 'lsp-headerline-breadcrumb-mode)

(desktop-save-mode 1)

(setq-default indicate-buffer-boundaries nil)

(set-fringe-mode 0)

;; todo add copilot.el

;; Configure howm mode
(require 'howm)
(setq howm-directory "~/stuff/howm/")
(setq howm-menu-lang 'en)
(global-set-key (kbd "C-c , ,") 'howm-menu)

;; perf
(setq show-paren-delay 0.05)
(setq font-lock-maximum-decoration '((t . 2)))
(setq treesit-font-lock-level 2)
(setq inhibit-compacting-font-caches t)
(setq redisplay-skip-fontification-on-input t)
(setq fast-but-imprecise-scrolling t)
(setq which-key-idle-delay 0.5)
(setq tooltip-delay 0.3)
(setq tooltip-short-delay 0.08)
(when (boundp 'pgtk-wait-for-event-timeout)
  (setq pgtk-wait-for-event-timeout 0.001))
(setq pgtk-use-im-context nil)
;; Apply to all future frames, including emacsclient frames
(add-to-list 'default-frame-alist '(wait-for-wm . nil))
;; Apply immediately to the startup frame if a GUI frame exists
(when (display-graphic-p)
  (modify-frame-parameters nil '((wait-for-wm . nil))))
(setq mouse-highlight nil)
(setq x-select-enable-clipboard-manager nil)
(setq x-selection-timeout 100)
(setq select-active-regions nil)
EOF
touch .emacs.d/custom.el

# mpv config
mkdir -p .config
mkdir -p .config/mpv
cat<<'EOF' > .config/mpv/mpv.conf
screenshot-format=png
screenshot-directory="~/stuff/mpv-screenshots"
screenshot-template="%f_%P"
pulse-latency-hacks=yes
fs=yes
cache=yes

sub-auto=all
slang=en
alang=en,eng,ja,jp,jpn

gamma=10
#panscan=1
profile=high-quality

hr-seek=yes
#af=lavfi=[dynaudnorm=f=75:g=25:p=0.55]

af=lavfi="pan=stereo|c0=FC+LFE+FL+BL+SL|c1=FC+LFE+FR+BR+SR,loudnorm=I=-14:LRA=1:tp=-1:linear=false:dual_mono=true"
EOF

cat<<'EOF' > .config/mpv/input.conf
WHEEL_DOWN    seek -10         # seek 10 seconds backward
WHEEL_UP   seek 10          # seek 10 seconds forward
EOF

# ranger config (disable preview pane)

mkdir -p .config/ranger
cat<<'EOF' > .config/ranger/rc.conf
set column_ratios 2,1,10
set preview_directories false
set preview_files false
set preview_images false
set collapse_preview true
set padding_right false

set sort mtime
set sort_reverse false
EOF

#  _               _
# | |__   ___  ___| |_ ___
# | '_ \ / _ \/ __| __/ __|
# | | | | (_) \__ \ |_\__ \
# |_| |_|\___/|___/\__|___/
#
curl -o /tmp/hosts https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts
#curl -o /tmp/hosts https://raw.githubusercontent.com/StevenBlack/hosts/master/alternates/fakenews-gambling-porn-social/hosts
curl -o /tmp/mozilla-hosts https://raw.githubusercontent.com/MrRawes/firefox-hosts/firefox-hosts/hosts
curl -o /tmp/crypto-hosts https://raw.githubusercontent.com/hoshsadiq/adblock-nocoin-list/master/hosts.txt
curl -o /tmp/fedi.json https://nodes.fediverse.party/nodes.json
for fedi_node in $(cat /tmp/fedi.json | jq -r .[]); do echo 0.0.0.0 $fedi_node; done > /tmp/fedi.txt
# merge the bad hosts
{
    echo "# matomo web analytics"
    echo "0.0.0.0 cdn.matomo.cloud"
    echo "# block mozilla telemetry"
    cat /tmp/mozilla-hosts
    echo "# block crypto hosts"
    cat /tmp/crypto-hosts
    echo "# add localhost"
    echo "127.0.1.1 $(hostname)"
    echo "# fedi hosts"
    cat /tmp/fedi.txt
} >> /tmp/hosts

sed -i '/0.0.0.0 addons.mozilla.org/d' /tmp/hosts

sudo cp /tmp/hosts /etc/hosts

#            _
#  _ __ ___ (_)___  ___
# | '_ ` _ \| / __|/ __|
# | | | | | | \__ \ (__
# |_| |_| |_|_|___/\___|
#

# stuff/ hierarchy
mkdir -p stuff/code
mkdir -p stuff/mpv-screenshots
mkdir -p stuff/backups
mkdir -p stuff/logs
mkdir -p stuff/torrents
mkdir -p stuff/images
mkdir -p stuff/org
mkdir -p stuff/howm

# file manager shortcuts
mkdir -p .config/gtk-3.0
cat <<EOF > .config/gtk-3.0/bookmarks
file:///home/ubuntu/Downloads
file:///home/ubuntu/Documents
file:///home/ubuntu/Pictures
file:///home/ubuntu/stuff
file:///home/ubuntu/stuff/code
file:///home/ubuntu/stuff/mpv-screenshots
file:///home/ubuntu/stuff/backups
file:///home/ubuntu/stuff/logs
file:///home/ubuntu/stuff/torrents
file:///home/ubuntu/stuff/images
file:///home/ubuntu/stuff/org
EOF

# add user to additional groups
{
    sudo adduser ubuntu docker
    sudo adduser ubuntu lxd
    sudo adduser ubuntu libvirt
} || true

#   __ _                        _ _
#  / _(_)_ __ _____      ____ _| | |
# | |_| | '__/ _ \ \ /\ / / _` | | |
# |  _| | | |  __/\ V  V / (_| | | |
# |_| |_|_|  \___| \_/\_/ \__,_|_|_|
#

sudo ufw default deny incoming
sudo ufw --force enable

sudo ufw logging on
sudo ufw allow in on lxdbr0
sudo ufw route allow in on lxdbr0
sudo ufw route allow out on lxdbr0

#   __ _           __
#  / _(_)_ __ ___ / _| _____  __
# | |_| | '__/ _ \ |_ / _ \ \/ /
# |  _| | | |  __/  _| (_) >  <
# |_| |_|_|  \___|_|  \___/_/\_\
#
#

mkdir -p .mozilla
mkdir -p .cache/mozilla

cat <<'EOF' > /tmp/policies.json
{
    "policies": {
        "CaptivePortal": false,
        "DisableBuiltinPDFViewer": true,
        "DisableFirefoxAccounts": true,
        "DisableFirefoxStudies": true,
        "DisablePocket": true,
        "DisableProfileRefresh": true,
        "DisableTelemetry": true,
        "DisplayBookmarksToolbar": "never",
        "DontCheckDefaultBrowser": true,
        "DisableFeedbackCommands": true,
        "DisableFirefoxScreenshots": true,
        "DisableDefaultBrowserAgent": true,
        "DisableEncryptedClientHello": false,
        "DisableProfileImport": true,
        "FirefoxSuggest": {
            "WebSuggestions": false,
            "SponsoredSuggestions": false,
            "ImproveSuggest": false,
            "Locked": true
        },
        "FirefoxHome": {
            "Search": false,
            "TopSites": false,
            "SponsoredTopSites": false,
            "Highlights": false,
            "Pocket": false,
            "SponsoredPocket": false,
            "Stories": false,
            "SponsoredStories": false,
            "Snippets": false,
            "Locked": true
        },
        "GenerativeAI": {
            "Enabled": false,
            "Chatbot": false,
            "LinkPreviews": false,
            "TabGroups": false,
            "Locked": true
        },
        "TranslateEnabled": false,
        "DNSOverHTTPS": {
            "Enabled": true,
            "Locked": true,
            "Fallback": false
        },
        "Homepage": {
            "URL": "about:blank",
            "Locked": true,
            "StartPage": "none"
        },
        "NewTabPage": false,
        "NoDefaultBookmarks": true,
        "SearchSuggestEnabled": false,
        "ShowHomeButton": false,
        "UserMessaging": {
            "WhatsNew": false,
            "ExtensionRecommendations": false,
            "FeatureRecommendations": false,
            "UrlbarInterventions": false,
            "SkipOnboarding": true,
            "MoreFromMozilla": false,
            "FirefoxLabs": false
        },
        "EnableTrackingProtection": {
            "Value": true,
            "Locked": true,
            "Cryptomining": true,
            "Fingerprinting": true,
            "EmailTracking": true,
            "SuspectedFingerprinting": true,
            "Category": "strict",
            "BaselineExceptions": false,
            "ConvenienceExceptions": false
        },
        "EncryptedMediaExtensions": {
            "Enabled": false,
            "Locked": true
        },
        "OverrideFirstRunPage": "about:blank",
        "OverridePostUpdatePage": "about:blank",
        "ExtensionSettings": {
            "uBlock0@raymondhill.net": {
                "installation_mode": "force_installed",
                "install_url": "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi",
                "default_area": "navbar",
                "private_browsing": true
            },
            "@testpilot-containers": {
                "installation_mode": "force_installed",
                "install_url": "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi",
                "default_area": "navbar"
            }
        },
        "Cookies": {
            "Behavior": "reject-tracker-and-partition-foreign"
        },
        "PDFjs": {
            "Enabled": false,
            "EnablePermissions": false
        },
        "HttpsOnlyMode": "force_enabled",
        "NetworkPrediction": false,
        "AutofillAddressEnabled": false,
        "AutofillCreditCardEnabled": false,
        "DisableSetDesktopBackground": true,
        "PromptForDownloadLocation": false,
        "NoDefaultBookmarks": true,
        "SkipTermsOfUse": true,
        "VisualSearchEnabled": false,
        "SearchEngines": {
            "PreventInstalls": true,
            "Remove": ["Google", "Bing", "DuckDuckGo", "eBay", "Perplexity"]
        },

        "Preferences":
        {
            "general.smoothScroll": { "Value": false, "Status": "locked" },
            "browser.altClickSave": { "Value": true, "Status": "locked" },
            "ui.key.menuAccessKeyFocuses": { "Value": false, "Status": "locked" },
            "dom.security.https_only_mode_ever_enabled": { "Value": true, "Status": "locked" },
            "browser.tabs.splitView.enabled": { "Value": false, "Status": "locked" },

            "full-screen-api.ignore-widgets": { "Value": true, "Status": "locked" },

            "keyword.enabled": { "Value": false, "Status": "locked" },
            "browser.fixup.alternate.enabled": { "Value": false, "Status": "locked" },
            "browser.urlbar.suggest.searches": { "Value": false, "Status": "locked" },

            "browser.sessionstore.interval": { "Value": 3600000, "Status": "locked" },

            "privacy.globalprivacycontrol.enabled": { "Value": true, "Status": "locked" },
            "privacy.donottrackheader.enabled": { "Value": true, "Status": "locked" },

            "network.http.referer.XOriginPolicy": { "Value": 2, "Status": "locked" },
            "network.http.referer.trimmingPolicy": { "Value": 2, "Status": "locked" },
            "network.dns.native_https_query": { "Value": true, "Status": "locked" }

        },
        "Bookmarks": []
    }
}
EOF
sudo mkdir -p /etc/firefox/policies
# bookmarks are kept in bookmarks.json so updating them needs no edits here
# regenerate on eclipse: python3 bm_convert.py > bookmarks.json
desktop_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
jq --indent 4 --slurpfile bm "$desktop_dir/bookmarks.json" '.policies.Bookmarks = $bm[0]' /tmp/policies.json > /tmp/policies.full.json
mv /tmp/policies.full.json /tmp/policies.json
jq . /tmp/policies.json # validate the json
sudo mv /tmp/policies.json /etc/firefox/policies

#
#   __ _ _ __   ___  _ __ ___   ___
#  / _` | '_ \ / _ \| '_ ` _ \ / _ \
# | (_| | | | | (_) | | | | | |  __/
#  \__, |_| |_|\___/|_| |_| |_|\___|
#  |___/
#

# no thanks
{
    systemctl --user stop tracker-miner-fs-3.service
    systemctl --user mask tracker-miner-fs-3.service
    rm -rf .cache/tracker3
} || true
# disable extensions
{
    gnome-extensions disable ding@rastersoft.com
    gnome-extensions disable tiling-assistant@ubuntu.com
    gnome-extensions disable ubuntu-appindicators@ubuntu.com
    gnome-extensions disable ubuntu-dock@ubuntu.com
} || true
dconf write /org/gnome/shell/enabled-extensions "@as []"
dconf write /org/gnome/shell/disable-user-extensions true
# lock screen after 10 minutes
dconf write /org/gnome/desktop/session/idle-delay 600
# disable edge tiling
dconf write /org/gnome/mutter/edge-tiling false
# set number of workspaces to 12
dconf write /org/gnome/mutter/dynamic-workspaces false
dconf write /org/gnome/desktop/wm/preferences/num-workspaces 12
# turn on dnd
dconf write  /org/gnome/desktop/notifications/show-banners false
# turn off login screen notifications
dconf write /org/gnome/desktop/notifications/show-in-lock-screen false
# disable indexing and searching
dconf write /org/gnome/desktop/search-providers/disabled "['org.gnome.Terminal.desktop', 'org.gnome.seahorse.Application.desktop', 'org.gnome.Settings.desktop', 'org.gnome.clocks.desktop', 'org.gnome.Characters.desktop', 'org.gnome.Calendar.desktop', 'org.gnome.Calculator.desktop', 'org.gnome.Nautilus.desktop']"
dconf write /org/freedesktop/tracker/miner/files/index-single-directories "@as []"
dconf write /org/freedesktop/tracker/miner/files/index-recursive-directories "@as []"
dconf write /org/gnome/desktop/search-providers/disable-external true
dconf write /org/gnome/desktop/privacy/remove-old-temp-files true
dconf write /org/gnome/desktop/privacy/remove-old-trash-files true
dconf write /org/gnome/desktop/privacy/remember-recent-files false
# reset theme to adwaita
dconf write /org/gnome/desktop/interface/cursor-theme "'Adwaita'"
dconf write /org/gnome/desktop/interface/icon-theme "'Adwaita'"
dconf write /org/gnome/desktop/interface/gtk-theme "'Adwaita'"
dconf write /org/gnome/desktop/sound/theme-name "'freedesktop'"
# add some keybindings
dconf write /org/gnome/desktop/input-sources/xkb-options "['caps:super']"
dconf write /org/gnome/desktop/wm/keybindings/move-to-center "['<Super>F2']"
# setup gnome weather
dconf write /org/gnome/GWeather4/temperature-unit "'centigrade'"
dconf write /org/gnome/Weather/locations "[<(uint32 2, <('Oxford', 'EGTK', true, [(0.90465476585696891, -0.022965042297741389)], [(0.90324279449210554, -0.021951006002332681)])>)>]"
dconf write /org/gnome/shell/weather/locations "[<(uint32 2, <('Oxford', 'EGTK', true, [(0.90465476585696891, -0.022965042297741389)], [(0.90324279449210554, -0.021951006002332681)])>)>]"
# dash apps
dconf write /org/gnome/shell/favorite-apps "['firefox_firefox.desktop', 'emacs.desktop', 'org.gnome.Nautilus.desktop', 'org.gnome.Terminal.desktop', 'transmission-gtk.desktop', 'virt-manager.desktop', 'com.obsproject.Studio.desktop', 'org.gnome.gThumb.desktop', 'org.gnome.SystemMonitor.desktop', 'org.gnome.Settings.desktop']"
# gnome world clocks
dconf write /org/gnome/shell/world-clocks/locations "[<(uint32 2, <('Beijing', 'ZBAA', true, [(0.69696814214530467, 2.0295270260429752)], [(0.69689057971334611, 2.0313596217575696)])>)>, <(uint32 2, <('New York', 'KNYC', true, [(0.71180344078725644, -1.2909618758762367)], [(0.71059804659265924, -1.2916478949920254)])>)>, <(uint32 2, <('Dallas', 'KDAL', true, [(0.57338429251143708, -1.690448351049749)], [(0.57217226606568217, -1.6895950770317414)])>)>]"
# nautilus
dconf write /org/gnome/nautilus/icon-view/default-zoom-level "'large'"
dconf write /org/gnome/nautilus/preferences/recursive-search "'never'"
dconf write /org/gnome/nautilus/preferences/default-sort-order "'mtime'"
dconf write /org/gnome/nautilus/preferences/default-sort-in-reverse-order true
dconf write /org/gnome/nautilus/icon-view/captions "['detailed_type', 'date_modified', 'size']"
dconf write /org/gnome/nautilus/preferences/show-delete-permanently true
dconf write /org/gnome/nautilus/preferences/show-create-link true
dconf write /org/gnome/nautilus/preferences/show-directory-item-counts "'never'"
# set power profile
dconf write /org/gnome/shell/last-selected-power-profile "'performance'"

#  _          _                          _
# | | ___   _| |__   ___ _ __ _ __   ___| |_ ___  ___
# | |/ / | | | '_ \ / _ \ '__| '_ \ / _ \ __/ _ \/ __|
# |   <| |_| | |_) |  __/ |  | | | |  __/ ||  __/\__ \
# |_|\_\\__,_|_.__/ \___|_|  |_| |_|\___|\__\___||___/
#
#

if [ ! -f "/usr/local/bin/kubectl" ]; then
    # check https://dl.k8s.io/release/stable.txt for latest
    curl -LO "https://dl.k8s.io/release/v1.33.1/bin/linux/amd64/kubectl"
    echo "5de4e9f2266738fd112b721265a0c1cd7f4e5208b670f811861f699474a100a3  kubectl" | sha256sum -c -
    chmod a+x kubectl
    sudo mv kubectl /usr/local/bin/kubectl
fi

if [ ! -f "/usr/local/bin/kind" ]; then
    # https://github.com/kubernetes-sigs/kind/releases
    curl -LO https://github.com/kubernetes-sigs/kind/releases/download/v0.29.0/kind-linux-amd64
    echo "c72eda46430f065fb45c5f70e7c957cc9209402ef309294821978677c8fb3284  kind-linux-amd64" | sha256sum -c -
    chmod +x kind-linux-amd64
    sudo mv kind-linux-amd64 /usr/local/bin/kind
fi

#                 _
#   ___ _   _ ___| |_ ___  _ __ ___
#  / __| | | / __| __/ _ \| '_ ` _ \
# | (__| |_| \__ \ || (_) | | | | | |
#  \___|\__,_|___/\__\___/|_| |_| |_|
#
#

# tablets
if [ `hostnamectl chassis` == "tablet" ]; then
    # suspend on power button press
    dconf write /org/gnome/settings-daemon/plugins/power/power-button-action "'suspend'"
    # don't lock on suspend
    dconf write /org/gnome/desktop/screensaver/ubuntu-lock-on-suspend false
    # turn on on-screen keyboard
    dconf write /org/gnome/desktop/interface/toolkit-accessibility true
    dconf write /org/gnome/desktop/a11y/applications/screen-keyboard-enabled true
    # set power saving profile
    dconf write /org/gnome/shell/last-selected-power-profile "'power-saver'"
    # reset to dynamic workspaces
    dconf write /org/gnome/mutter/dynamic-workspaces true

    # on tablets we don't want to hide the tab bar
    # snap
    for profile_dir in $(find snap/firefox/common/.mozilla/firefox/ -name '*.default*'); do
        rm "$profile_dir/chrome/userChrome.css"
    done

    # other
    for profile_dir in $(find .mozilla/firefox/ -name '*.default*'); do
        rm "$profile_dir/chrome/userChrome.css"
    done
fi

if [ `hostnamectl chassis` == "vm" ]; then
    # don't lock the screen in virtual machines
    dconf write /org/gnome/desktop/screensaver/lock-enabled false
fi

#   __             _
#  / _| ___  _ __ | |_ ___
# | |_ / _ \| '_ \| __/ __|
# |  _| (_) | | | | |_\__ \
# |_|  \___/|_| |_|\__|___/
#

mkdir -p .fonts
cd .fonts

# Download Iosevka
wget -nc https://github.com/be5invis/Iosevka/releases/download/v33.2.3/PkgTTC-Iosevka-33.2.3.zip
echo "ba2cb426b9d21d7c1a6a54efe63461cb1c166081d4aacf8467f8f672e0491caa  PkgTTC-Iosevka-33.2.3.zip" | sha256sum -c -
unzip PkgTTC-Iosevka-33.2.3.zip
# Download scientifica
wget -nc https://github.com/oppiliappan/scientifica/releases/download/v2.3/scientifica.tar
echo "f0857869a0e846c6f175dcb853dd1f119ea17a75218e63b7f0736d5a8e1e8a7f  scientifica.tar" | sha256sum -c -
# the archive stores its dirs 555, so a re-run cannot overwrite them in place
chmod -R u+w scientifica 2>/dev/null
tar --overwrite -xf scientifica.tar
# Download JetBrains Mono
wget -nc https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip
echo "6f6376c6ed2960ea8a963cd7387ec9d76e3f629125bc33d1fdcd7eb7012f7bbf  JetBrainsMono-2.304.zip" | sha256sum -c -
unzip JetBrainsMono-2.304.zip
# Copy scientifica config (90 - fixed width font)
cat <<EOF > /tmp/91-scientifica.conf
<match target="scan">
    <test name="family">
        <string>scientifica</string>
    </test>
    <edit name="spacing">
        <int>90</int>
    </edit>
</match>
EOF
sudo cp /tmp/91-scientifica.conf /etc/fonts/conf.d/91-scientifica.conf

cd ..
