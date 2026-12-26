;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2026 Stampede <stampede@tutamail.com>
;;; Copyright © 2026 Edouard Klein <edk@beaver-labs.com>
;;;
;;; This file is part of GNU Guix.
;;;
;;; GNU Guix is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; GNU Guix is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with GNU Guix.  If not, see <http://www.gnu.org/licenses/>.

(define-module (gnu packages noctalia)
  #:use-module (gnu packages)
  #:use-module (gnu packages acl)
  #:use-module (gnu packages backup)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages calendar)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages cpp)
  #:use-module (gnu packages crypto)
  #:use-module (gnu packages curl)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gawk)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages graphics)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages hardware)
  #:use-module (gnu packages image)
  #:use-module (gnu packages jemalloc)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages lua)
  #:use-module (gnu packages markup)
  #:use-module (gnu packages maths)
  #:use-module (gnu packages multiprecision)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages polkit)
  #:use-module (gnu packages pulseaudio)
  #:use-module (gnu packages shellutils)
  #:use-module (gnu packages stb)
  #:use-module (gnu packages version-control)
  #:use-module (gnu packages window-management)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xml)
  #:use-module (guix build-system meson)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages))

(define-public luciole
  (package
    (name "luciole")
    (version "1.3.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/noctalia-dev/luciole")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0m769ai2m5dklncpy6q04v9xjmbpq6rcjpppnaqjz3sbxy5xp041"))))
    (build-system meson-build-system)
    (arguments
     (list
      #:build-type "release"
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'fix-stb-header-paths
            (lambda _
              (substitute* (find-files "." "\\.cpp$|^meson\\.build$")
                (("\\bstb/stb_") "stb_"))))
          (add-before 'check 'set-assets-dir
            (lambda _
              (setenv "LUCIOLE_ASSETS_DIR" "../source/assets"))))))
    (native-inputs (list pkg-config wayland-protocols))
    (inputs (list acl
                  cairo
                  curl
                  fontconfig
                  freetype
                  gdk-pixbuf
                  glib
                  harfbuzz
                  libarchive
                  libpng
                  (librsvg-for-system)
                  libxkbcommon
                  libxml2
                  mesa
                  nlohmann-json
                  pango
                  stb-image-resize2
                  tomlplusplus
                  wayland
                  xz))
    (home-page "https://noctalia.dev/luciole")
    (synopsis "Wayland-native file manager")
    (description
     "Luciole is a native Wayland file manager using Noctalia rendering and
controls.

Note: @code{gvfs-service-type} is required by luciole for some
functionalities.")
    (license license:expat)))

(define-public noctalia-greeter
  (package
    (name "noctalia-greeter")
    (version "1.7.1")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/noctalia-dev/noctalia-greeter")
                    (commit (string-append "v" version))))
              (file-name (git-file-name name version))
              (sha256
               (base32
                "0c0sa37bs5m05mbdwmfaqq46yv73iyhd1incinz96sbjs7vc127a"))
              (modules '((guix build utils)))
              (snippet
               #~(begin
                   (delete-file-recursively "third_party")
                   (substitute* "meson.build"
                     ((".*third_party.*" all) (string-append "#" all)))))))
    (build-system meson-build-system)
    (arguments
     (list
      #:build-type "plain" ; as per upstream PACKAGING.md
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'patch-shell-paths
            (lambda* (#:key inputs #:allow-other-keys)
              (substitute* (append (find-files "src" "\\.(sh|cpp)$")
                                   (find-files "tests" "\\.(sh|cpp|py)$"))
                (("/bin/sh") (search-input-file inputs "bin/sh")))))
          (add-after 'unpack 'fix-stb-header-path
            (lambda _
              (substitute* "meson.build"
                (("stb/stb_image_resize2.h")
                 "stb_image_resize2.h"))
              (substitute* (find-files "." "\\.(cpp|c|h|hpp)$")
                (("#include <stb/stb_image_resize2.h>")
                 "#include <stb_image_resize2.h>")))))))
    (native-inputs (list pkg-config wayland-protocols))
    (inputs (list cairo
                  fontconfig
                  freetype
                  glib
                  harfbuzz
                  libinput
                  libjxl
                  (librsvg-for-system)
                  libwebp
                  libxkbcommon
                  libxml2
                  mesa
                  nlohmann-json
                  pango
                  stb-image-resize2
                  tomlplusplus
                  wayland
                  wlroots
                  wuffs))
    (home-page "https://noctalia.dev/greeter")
    (synopsis "Noctalia-coupled greetd greeter")
    (description
     "A minimal login greeter for greetd that matches the look and feel of
Noctalia Shell.")
    (license license:expat)))

(define-public noctalia-material-color-utilities-cpp
  ;; Upstream Noctalia developers say that the cpp part of
  ;; material color utilites is unmaintained for 2 years
  ;; and this is a patched version to make colors look right
  ;; in Noctalia
  (let ((commit "1a34bd2d696a5dd669beca679546ad72209d0937")
        (revision "0"))
    (package
      (inherit material-color-utilities-cpp)
      (name "noctalia-material-color-utilities-cpp")
      (version (git-version "0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
                (url (string-append "https://github.com/material-foundation/"
                                    "material-color-utilities"))
                (commit commit)))
         (file-name (git-file-name name version))
         (patches
          (search-patches "material-color-utilities-cpp-build.patch"
                          "noctalia-material-color-utilities-cpp-patch.patch"))
         (sha256
          (base32 "0cjlr0s5bh752zajcsf64rd4wn01nzcndfn4yw32z5mlak47b19a"))))
      (synopsis "Noctalia's patched material color utilities")
      (description
       "This is a patched material color utilities cpp package for use in
Noctalia-shell.  It modifies quantization and temperature calculations compared
to the original package."))))

(define-public noctalia-shell
  (package
    (name "noctalia-shell")
    (version "5.8.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
              (url "https://github.com/noctalia-dev/noctalia")
              (commit (string-append "v" version))))
       (file-name (git-file-name "noctalia" version))
       (sha256
        (base32 "09xkksygyp3av2isq04yfl6vdl94zdflhzxxxf09rpw5xjmimsyl"))
       (modules '((guix build utils)))
       (snippet
        #~(begin
            ;; All bundled libraries are provided by package inputs.
            (delete-file-recursively "third_party")
            (delete-file-recursively "lib/third_party")))))
    (build-system meson-build-system)
    (arguments
     (list
      #:build-type "release"
      #:configure-flags
      #~(list "-Dtests=enabled"
              "-Dnative_optimizations=false"
              "-Djemalloc=enabled"
              "-Dsystem_libraries=true")
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'patch-shell-paths
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((shell (search-input-file inputs "bin/sh")))
                (substitute* (append (find-files "src" "\\.(sh|cpp)$")
                                     (find-files "tests" "\\.(sh|cpp)$"))
                  (("/bin/sh") shell))
                (substitute* "assets/dev.noctalia.Noctalia.desktop"
                  (("Exec=sh ")
                   (string-append "Exec=" shell " "))))))
          (add-after 'unpack 'fix-stb-header-paths
            (lambda _
              (substitute* (find-files "." "\\.cpp$|^meson\\.build$")
                (("\\bstb/stb_") "stb_"))))
          (add-before 'check 'set-test-tmpdir
            (lambda _
              ;; Prevent test failure due to too long a socket path
              (setenv "TMPDIR" "/tmp")))
          (add-before 'check 'set-test-assets-directory
            (lambda _
              (setenv "NOCTALIA_APP_ASSETS_DIR" "../source/assets")
              (setenv "NOCTALIA_LIBRARY_ASSETS_DIR" "../source/lib/assets")))
          (add-after 'install 'install-documentation
            (lambda _
              (let ((documentation (string-append #$output
                                                  "/share/doc/noctalia")))
                (install-file "../source/CREDITS.md" documentation)
                (install-file "../source/LICENSE" documentation))))
          (add-after 'install-documentation 'install-completions
            (lambda _
              (for-each
               (lambda (shell path)
                 (let ((completion (string-append #$output "/" path)))
                   (mkdir-p (dirname completion))
                   (with-output-to-file completion
                     (lambda _
                       (invoke (string-append #$output "/bin/noctalia")
                               "completions" shell)))))
               '("bash" "zsh" "fish")
               '("share/bash-completion/completions/noctalia"
                 "share/zsh/site-functions/_noctalia"
                 "share/fish/vendor_completions.d/noctalia.fish"))))
          (add-after 'install-completions 'wrap-runtime-dependencies
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((runtime-path
                     (map (lambda (command)
                            (dirname (search-input-file inputs
                                      command)))
                          '("bin/awk"          ;theme hook text processing
                            "bin/bash"         ;theme hook interpreter
                            "bin/cat"          ;coreutils for theme hooks
                            "bin/cmp"          ;avoid rewriting unchanged themes
                            "bin/dconf"        ;optional GTK theme sync
                            "bin/ddcutil"      ;external monitor brightness
                            "bin/fc-list"      ;font picker
                            "bin/git"          ;plugin Git sources and updates
                            "bin/grep"         ;theme hook text processing
                            "bin/pgrep"        ;theme hook process detection
                            "bin/sed"          ;theme hook text processing
                            "bin/wl-mirror"    ;display mirroring
                            "bin/wlr-randr"    ;fallback display power control
                            "bin/xdg-open")))) ;open links and OAuth pages.
                (wrap-program (string-append #$output "/bin/noctalia")
                  `("PATH" ":" prefix
                    ,runtime-path))))))))
    (native-inputs
     (list dbus                         ;run D-Bus integration test
           pkg-config                   ;locate build dependencies
           tzdata-for-tests))
    (inputs
     (list
      bash-minimal                          ;for wrapper and shell commands
      cairo                                 ;2D and text rendering
      coreutils-minimal                     ;standard tools for theme hooks
      curl                                  ;HTTP client library
      dconf                                 ;(opt) GTK theme synchronization
      ddcutil                               ;(opt) external monitor brightness
      diffutils                             ;cmp for theme hooks
      fontconfig                            ;font discovery and fc-list
      freetype                              ;font rasterization
      gawk                                  ;awk for theme hooks
      git-minimal                           ;plugin Git sources and updates
      glib                                  ;GIO and GObject support
      gmp                                   ;arbitrary-precision arithmetic
      grep                                  ;pattern matching for theme hooks
      harfbuzz                              ;text shaping
      jemalloc                              ;recommended allocator on glibc
      libical                               ;iCalendar parsing
      libjxl                                ;JPEG XL image decoding
      libqalculate                          ;calculator launcher provider
      libsndfile                            ;sound effect decoding
      (librsvg-for-system)                  ;SVG image decoding
      libsecret                             ;Secret Service client
      libsodium                             ;encrypted state storage
      libwebp                               ;WebP image decoding
      libxkbcommon                          ;keyboard handling
      libxml2                               ;XML parsing
      linux-pam                             ;lock-screen authentication
      md4c                                  ;notification Markdown parsing
      mesa                                  ;EGL and OpenGL ES rendering
      mpfr                                  ;floating-point arithmetic
      nlohmann-json                         ;JSON parsing
      (list fzy "static")                   ;fuzzy matcher library
      (list luau "static")                  ;plugin scripting engine
      noctalia-material-color-utilities-cpp ;color utilities
      wuffs                                 ;image decoder
      pango                                 ;text layout
      pipewire-minimal                      ;PipeWire client library
      polkit                                ;authorization agent and pkexec
      procps                                ;pgrep and pkill for theme hooks
      sdbus-c++                             ;D-Bus client and service support
      sed                                   ;stream editing for theme hooks
      stb-image-resize2                     ;image resizing headers
      stb-image-write                       ;image encoding headers
      tomlplusplus                          ;configuration parsing
      upower                                ;UPower daemon; enabled separately
      wayland                               ;Wayland client library and scanner
      wayland-protocols                     ;Wayland protocol definitions
      wireplumber-minimal                   ;WirePlumber client library
      wl-mirror                             ;display mirroring
      wlr-randr                             ;fallback display power control
      xdg-utils))                           ;Open links and OAuth pages.
    (home-page "https://github.com/noctalia-dev/noctalia")
    (synopsis "Wayland desktop shell")
    (description
     "Noctalia is a full Wayland desktop shell providing bars, a dock,
launcher, notifications, a lock screen, wallpaper management, and settings.")
    (license (list license:expat
                   license:asl2.0
                   license:cc-by3.0
                   license:cc-by-sa3.0))))

