
;; MAP CTRL -> CAPSLOCK !!

;; -- Visual Options --
(setq inhibit-startup-message t)

(scroll-bar-mode -1)            ; Disable visible scrollbar
(tool-bar-mode -1)              ; Disable the toolbar
(tooltip-mode -1)               ; Disable tooltips
(set-fringe-mode 10)            ; Give some breathing room
(add-to-list 'default-frame-alist '(undecorated . t))   ;Hide Windows title bar
(add-to-list 'default-frame-alist '(fullscreen . maximized))

(display-time-mode 1)           ; Show the time

(menu-bar-mode -1)              ; Disable menu bar

(setq visible-bell t)           ; Visible dings for bad key

(global-auto-revert-mode 1)     ; Auto Update Buffers as files change

;;-- Fonts and Themes --

;(set-face-attribute 'default nil :font "ProggyClean Nerd Font Mono" :height 130)
;(set-face-attribute 'default nil :font "AnonymicePro Nerd Font Mono" :height 130)
(set-face-attribute 'default nil :font "FiraMono Nerd Font" :height 110)


(use-package doom-themes) ; M-x counsel load themes

(setq custom-safe-themes t) ; Always load themes. Trust all
(load-theme `doom-nord-light t)

;; -- Keybinds --

;; 1. Rebind C-z to perform a standard Undo action instead of minimizing
(global-set-key (kbd "C-z") 'undo)

;; 2. Map Ctrl + Shift + z to redo
(global-set-key (kbd "C-S-z") 'undo-redo)

;; 3. Navigate across split screens (windows) using C-x and Arrow keys
(global-set-key (kbd "C-x <up>") 'windmove-up)
(global-set-key (kbd "C-x <down>") 'windmove-down)
(global-set-key (kbd "C-x <left>") 'windmove-left)
(global-set-key (kbd "C-x <right>") 'windmove-right)

;; 4. Make ESC quit prompts
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

;; -- Package Management --

;; Initialize package sources
(require 'package)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("org" . "https://orgmode.org/elpa/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))

(unless package-archive-contents
 (package-refresh-contents))

;; Initialize use-package on non-Linux platforms
(unless (package-installed-p 'use-package)
   (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

(use-package command-log-mode) ;; Package for tracking commands (M-x clm/toggle-command-line-mode)

;; -- Ivy and Counsel for Completion
(use-package ivy
  :diminish
  :bind (("C-s" . swiper)
         :map ivy-minibuffer-map
         ("TAB" . ivy-alt-done)	
         ("C-l" . ivy-alt-done)
         ("C-j" . ivy-next-line)
         ("C-k" . ivy-previous-line)
         :map ivy-switch-buffer-map
         ("C-k" . ivy-previous-line)
         ("C-l" . ivy-done)
         ("C-d" . ivy-switch-buffer-kill)
         :map ivy-reverse-i-search-map
         ("C-k" . ivy-previous-line)
         ("C-d" . ivy-reverse-i-search-kill))
  :config
  (ivy-mode 1))

(use-package ivy-rich
  :init
  (ivy-rich-mode 1))

(use-package counsel
  :bind (("M-x" . counsel-M-x)
	 ("C-x b" . counsel-ibuffer)
	 ("C-x C-f" . counsel-find-file)
	 :map minibuffer-local-map
	 ("C-r" . 'counsel-minibuffer-history))
  :config
  (setq ivy-initial-inputs-alist nil)) ;; Don't start searches with ^

;; -- Company (for in-code path completion) --
(use-package company
  :ensure t
  :init
  (global-company-mode t)
  :config
  ;; Make dropdowns feel snappy (100ms delay, starts showing after 1 character)
  (setq company-idle-delay 0.1
        company-minimum-prefix-length 1)

  ;; Make sure it turns on in SAS and ESS buffers
  (add-hook 'sas-mode-hook #'company-mode)
  (add-hook 'ess-mode-hook #'company-mode))


;; -- Helpful --
(use-package helpful
  :custom
  (counsel-describe-function-function #'helpful-callable)
  (counsel-describe-variable-function #'helpful-variable)
  :bind
  ([remap describe-function] . counsel-describe-function)
  ([remap describe-command] . helpful-command)
  ([remap describe-variable] . counsel-describe-variable)
  ([remap describe-key] . helpful-key))


;; -- Doom Modeline --

(use-package nerd-icons
  :ensure t)

(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1)
  :custom (doom-mode-height 15))


;; -- Enable Line Numbers --

(column-number-mode)
(global-display-line-numbers-mode t)

;; But not for certain modes
(dolist (mode '(org-mode-hook
		term-mode-hook
		eshell-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

;; -- Use Rainbow Delimiters --x

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

;; -- Emacs Packages --

(use-package which-key
  :ensure nil ; Tell use-package not to look for it on ELPA/MELPA
  :init
  (which-key-mode))

(use-package dired
  :ensure nil
  :bind (:map dired-mode-map
	      ("C-f" . dired-isearch-filenames)))



;; -- Dired Settings --

;; Force Dired file sizes to be human-readable
(setq dired-listing-switches "-alh")

;; Force Dired to reuse the current buffer when navigating directories
(setq dired-kill-when-opening-new-dired-buffer t)




;; -- Reading .eml files --

(defun my-clean-eml-headers ()
  "Clean up and hide messy headers in .eml files, leaving only vital info."
  (interactive)
  (let ((inhibit-read-only t))
    ;; 1. Strip out trailing carriage returns (^M) across the whole buffer
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "\r$" nil t)
        (replace-match "")))

    ;; 2. Process headers
    (save-excursion
      (goto-char (point-min))
      (let ((keep-headers '("^From:" "^To:" "^CC:" "^Subject:" "^Date:")))
        (while (and (not (eobp)) 
                    (not (looking-at "^$"))
                    (not (looking-at "^--")))
          (let ((line-end (line-end-position))
                (matched nil))
            (dolist (hdr keep-headers)
              (when (looking-at hdr)
                (setq matched t)))
            
            (if (not matched)
                (delete-region (line-beginning-position) (1+ line-end))
              (forward-line 1))))))
    
    ;; 3. Clean up ugly MIME boundaries from the body display
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^--_00[0-9]_.*$" nil t)
        (replace-match "")))
    (set-buffer-modified-p nil)))

(define-derived-mode eml-viewer-mode text-mode "EML Viewer"
  "Major mode for cleanly viewing EML files."
  (my-clean-eml-headers)
  (view-mode 1))

(add-to-list 'auto-mode-alist '("\\.eml\\'" . eml-viewer-mode))

;; ==========================================
;; SAS CONFIG
;; ==========================================

(use-package ess-site
  :ensure nil                     ; ESS is natively bundled with Emacs Modified
  :demand t                       ; Force initialization
  :mode ("\\.sas\\'" . SAS-mode)  ; ESS uses SAS-mode (capital SAS)
  :config
  ;; Global Session Overrides: Map perfectly across the session
  (global-set-key (kbd "<f3>") 'ess-sas-submit)
  (global-set-key (kbd "<f5>") 'ess-sas-goto-log)
  (global-set-key (kbd "<f6>") 'ess-sas-goto-lst))

(defun my-copy-sas-remote-command ()
  "Format the Windows SAS execution command for the current file and copy it to the clipboard."
  (interactive)
  (if (buffer-file-name)
      (let* ((abs-path (buffer-file-name))
             ;; Replace the extension to generate matching log and lst paths
             (log-path (concat (file-name-sans-extension abs-path) ".log"))
             (lst-path (concat (file-name-sans-extension abs-path) ".lst"))
             ;; Construct the exact execution string
             (sas-cmd (format "\"C:\\Program Files\\SASHome\\SASFoundation\\9.4\\sas.exe\" -sysin \"%s\" -log \"%s\" -print \"%s\""
                              abs-path log-path lst-path)))
        (kill-new sas-cmd)
        (message "Copied SAS command for %s to clipboard!" (file-name-nondirectory abs-path)))
    (error "Buffer is not visiting a file!")))

;; Bind F4 globally so it is always available
(global-set-key (kbd "<f4>") 'my-copy-sas-remote-command)

;; -- Configure Opening PDFs and RTFs --

;; Open PDFs externally
;; Automatically hand off PDFs and RTFs to Windows and switch Emacs to the directory
(defun my-open-external-and-view-directory ()
  "Launch PDFs and RTFs in default Windows apps and switch Emacs to their folder directory."
  (interactive)
  (let ((file-name (buffer-file-name)))
    ;; The match condition checks for either .pdf or .rtf (case-insensitive)
    (when (and file-name (string-match-p "\\.\\(pdf\\|rtf\\)\\'" (downcase file-name)))
      ;; 1. Tell Windows to open the file using its default handler
      (w32-shell-execute "open" file-name)
      ;; 2. Switch the current Emacs buffer into its parent directory folder
      (dired (file-name-directory file-name)))))

;; Assign this rule to trigger for both .pdf and .rtf extensions
(setq auto-mode-alist (cons '("\\.\\(pdf\\|rtf\\)\\'" . my-open-external-and-view-directory) auto-mode-alist))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("f64189544da6f16bab285747d04a92bd57c7e7813d8c24c30f382f087d460a33"
     default))
 '(inhibit-startup-screen t)
 '(package-selected-packages
   '(command-log-mode company counsel dired-narrow doom-modeline
		      doom-themes helpful ivy ivy-rich pdf-tools
		      rainbow-delimiters)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )


;; Copy over SAS Template to current directory

(defun copy-sas-template (new-name)
  "Prompt for a NEW-NAME and copy the master SAS template file to the current directory."
  (interactive
   (let* ((template-path "e:/Users/ry28926/General-Setup.sas")
          (default-name (file-name-nondirectory template-path))
          (prompt (format "Enter new filename (default %s): " default-name)))
     (list (read-string prompt nil nil default-name))))
  
  (let* ((template-path "e:/Users/ry28926/General-Setup.sas")
         (dest-dir default-directory)
         (dest-path (expand-file-name new-name dest-dir)))
    (cond
     ((not (file-exists-p template-path))
      (error "Error: Template file not found at %s" template-path))
     ((string-empty-p (string-trim new-name))
      (error "Error: Filename cannot be empty"))
     (t
      (copy-file template-path dest-path t)
      (message "SAS template copied to %s" dest-path)
      ;; Refresh dired if we are currently looking at the target directory
      (when (derived-mode-p 'dired-mode)
        (revert-buffer))))))


;; Create project `notes.txt` file as a standard template
;; USAGE; M-x dired-create-notes-template in dired

(defun dired-create-notes-template (target-dir)
  "Create a standardized notes.txt template.
Defaults to the current directory when called from Dired."
  (interactive
   (list (read-directory-name "Create notes.txt in directory: " 
                              (if (derived-mode-p 'dired-mode)
                                  (dired-current-directory)
                                default-directory))))
  (let* ((file-path (expand-file-name "notes.txt" target-dir))
         (template-content
"========================================================================
PROJECT: [Project Title]
========================================================================
Date Started:     [YYYY-MM-DD]
Collaborator:     [Name / Department / Institution]
Biostatistician:  [Ryan Gallagher]
Status:           [Active / On Hold / Completed]

------------------------------------------------------------------------
1. PROJECT OVERVIEW & CONTEXT
------------------------------------------------------------------------
[A brief 2-3 sentence summary of the project's core objectives, scientific
questions, or clinical/analytical context.]


------------------------------------------------------------------------
2. KEY GOALS & DELIVERABLES
------------------------------------------------------------------------
- [ ] Goal 1: [e.g., Cohort selection and data cleaning]
- [ ] Goal 2: [e.g., Primary statistical analysis and modeling]
- [ ] Goal 3: [e.g., Manuscript draft / generating tables & figures]


------------------------------------------------------------------------
3. DATA & ENVIRONMENT (Quick Reference)
------------------------------------------------------------------------
- Working Directory: `[Path to project folder or server directory]`
- Raw Data Source:   `[File name / database query reference]`
- Output/Results:    `[Path to final reports, html, or pdfs]`


------------------------------------------------------------------------
4. TIMELINE & PROGRESS LOG (Reverse Chronological)
------------------------------------------------------------------------

[YYYY-MM-DD] - [Meeting / Progress Milestone]
--------------------------------------------------
* Discussed: 
  - 
* Decisions Made: 
  - 
* Next Steps:
  - [ ] Task A
  - [ ] Task B


[YYYY-MM-DD] - Project Kickoff
--------------------------------------------------
* Discussed: Initial scope, variable definitions, and analysis plan.
* Next Steps:
  - [ ] Set up local repository and project structure.
  - [ ] Run initial descriptive statistics on raw dataset.

========================================================================\n"))
    
    (if (file-exists-p file-path)
        (message "Abort: notes.txt already exists in %s" target-dir)
      (with-temp-file file-path
        (insert template-content))
      (message "Created notes.txt in %s" target-dir)
      ;; Refresh the Dired buffer so the new file shows up immediately
      (when (derived-mode-p 'dired-mode)
        (revert-buffer)))))
