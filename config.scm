;; 这是由图形安装程序生成的操作系统配置。
;; 安装完成后，您可以学习并修改此文件以调整系统配置，
;; 并将其传递给 'guix system reconfigure' 命令以生效您的更改。

;; 指示要导入哪些模块以访问此配置中使用的变量。
(use-modules (gnu)
             (nonguix)
             ;;(nongnu packages linux)
             ;;(nongnu system linux-initrd)
             )
(use-service-modules cups desktop networking ssh xorg shepherd)
(use-package-modules gnuzilla emacs wm fonts version-control admin linux
             terminals bittorrent containers)

;; 系统级垃圾回收：每天凌晨5点运行，确保至少10GB可用空间
(define system-gc-timer
  (shepherd-timer '(system-garbage-collection)
    #~(calendar-event #:hours '(5) #:minutes '(0))
    #~(("/run/current-system/profile/bin/guix" "gc" "-F" "100G"))
    #:requirement '(guix-daemon))
)

;; 用户级世代清理：每周日凌晨2点，删除3天前的所有用户旧世代
(define user-generations-cleanup-timer
  (shepherd-timer 'user-generations-cleanup
                  "0 2 * * 0"  ; Vixie cron 语法：每周日2:00
                  #~(("/run/current-system/profile/bin/guix"
                      "gc" "--delete-generations=3d")
                  #:requirement '(guix-daemon)))
)

(operating-system
  (locale "zh_CN.utf8")
  (timezone "Asia/Shanghai")
  (keyboard-layout (keyboard-layout "us"))
  (host-name "guix")
  ;;(kernel linux)
  ;;(kernel linux-libre-7.0)
  ;;(initrd microcode-initrd)
  (firmware (append (list linux-firmware) %base-firmware))

  ;; 用户账户列表（'root' 是隐含的）。
  (users (cons* (user-account
                 (name "qxx")
                 (comment "Qxx")
                 (group "users")
                 (home-directory "/home/qxx")
                 (supplementary-groups '("wheel" "netdev" "audio" "video")))
                %base-user-accounts))

  ;; packages
  (packages
   (append (list
            ;;fonts
            font-google-noto
            font-wqy-microhei
            font-adobe-source-han-serif
            font-adobe-source-han-sans
            ;;浏览器
            icecat
            ;;工具
            git btop emacs kitty aria2
            ;;容器
            distrobox)
           %base-packages))

  ;; 以下是系统服务列表。要搜索可用
  ;; 服务，请在终端运行 'guix system search KEYWORD'。
  (services
   (append
    (list
     (service gnome-desktop-service-type)
     (service openssh-service-type)
     (set-xorg-configuration
      (xorg-configuration
       (keyboard-layout keyboard-layout))))
    (modify-services %desktop-services
      (guix-service-type config =>
       (guix-configuration
        (inherit config)
        (substitute-urls
         (append (list "https://mirror.sjtu.edu.cn/guix"
                       "https://substitutes.nonguix.org")
                 %default-substitute-urls)))))))

  (bootloader (bootloader-configuration
               (bootloader grub-efi-bootloader)
               (targets (list "/boot/efi"))
               (keyboard-layout keyboard-layout)))

  (swap-devices (list (swap-space
                       (target (uuid
                                "8f6f054c-03eb-48b3-8540-ce30e743bad4")))))

  ;; 这是被“挂载”的文件系统列表。唯一的
  ;; 文件系统标识符（"UUID"）可以通过
  ;; 在终端运行 'blkid' 获得。
  (file-systems (cons* (file-system
                         (mount-point "/boot/efi")
                         (device (uuid "FCCD-9512" 'fat32))
                         (type "vfat"))
                       (file-system
                         (mount-point "/")
                         (device (uuid
                                  "2a7652e9-d008-49fb-a8a9-bbc71850b9ec" 'ext4))
                         (type "ext4"))
                       %base-file-systems)))
