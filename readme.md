# Windows ricing stack
This repo is just a dumpster for my dotfiles and personal configurations for various programs, but it also includes an install script, written in PowerShell, and requiring WinGet.

When you finish setting everything up, your Windows machine will look like one of those screenshots of riced up Arch installations running Hyprland. You will get a tiling window manager, a task bar with some nice widgets, a few aesthetic wallpapers, dynamic color palettes for your terminal that change based on your background image, a custom, color-changing, slightly annoying and oversharing shell prompt, a transparent file explorer that will make it objectively harder to see anything at all, a search bar that you will probably forget about, and then, after being locked out of your computer because you never learned to exit Neovim, you will finally be able to say: "I use Windows btw".

## Components
- **Tiling window manager :** GlazeWM
- **Taskbar**: YASB
- **App Launcher:** Flow Launcher
- **Shell:** PowerShell 7
- **Shell Prompt:** Oh My Posh
- **Terminal Emulator:** Windows Terminal
- **Terminal Font:** JetBrainsMono Nerd Font
- **Text Editor:** Neovim
- **Wallpaper and Color Palette Manager:** Pywal16/Winwal

And custom settings for almost everything.

## Optional but recommended components
-   [WindHawk](https://windhawk.net/)  - Mods for Windows 11, not available for Windows 10: Windows taskbar customization, file explorer transparency and more -> Settings included in this repo
- [Terminal-Icons](https://github.com/devblackops/Terminal-Icons) - Icons for your files and folders in the terminal
-   [wal-theme](https://marketplace.visualstudio.com/items?itemName=dlasagno.wal-theme)  - Wal Theme for VS Code
-   [GlassIt-VSC](https://marketplace.visualstudio.com/items?itemName=s-nlf-fh.glassit)  - Transparency for VS Code 


## How to install
First of all, check if you have WinGet installed. If not, read this:
> https://learn.microsoft.com/en-us/windows/package-manager/winget/

Or download and install from here:
> https://aka.ms/getwinget

Once WinGet is installed and set up, clone or download the repo and run *install-script.ps1* with PowerShell. If PowerShell does not let you run it and throws an error message, it probably has something to do with your execution policies. Recommended read:
> https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-7.6

Or, alternatively, you can just use the following command, changing the path to the actual path of install-script.ps1 in your system:
**`Unblock-File -Path "C:\Users\User\w11_rice\install-script.ps1"`**

The script should then install all the necessary programs. You may or may not need to add Python to PATH, read the logs from the install script, or check if it works from the CLI first, if not, read this:
> https://learn.microsoft.com/en-us/previous-versions/office/developer/sharepoint-2010/ee537574(v=office.14)

After everything is installed: 
1. Uninstall Zebar, which comes bundled wih GlazeWM.
2. Then move the contents of the **`w11_rice\Users\User`** folder into your own user folder. If you already had any of these programs, you may want to backup your configuration files before doing this step.
3. Run GlazeWM, YASB and Flow Launcher. Add them to your startup apps.
5. Launch Windows Terminal
6. Edit your PowerShell profile with **`nvim $PROFILE`** (you can use notepad or code or any other text editor instead). If you get an execution policy error, scroll up and read the page I provided or just type **`Unblock-File -Path $PROFILE`** and call it a day.

Inside of your PowerShell profile, you will find a few things, among them, this block at the end:

```
# TERMINAL ICONS

if ($Host.Name  -eq  "ConsoleHost"  -or  $Host.Name  -eq  "Visual Studio Code Host") {

    Import-Module  -Name Terminal-Icons -ErrorAction SilentlyContinue

    # Fixes Terminal-Icons file name background color

    if ($PSStyle) {

    $PSStyle.FileInfo.Directory =  "`e[38;2;255;255;255m"

    }

}
```
If you are NOT using Terminal-Icons, you can remove this part, leave it as it is otherwise. I strongly recommend getting Terminal-Icons, though.

Now, edit **`\.config\yasb\config.yaml`**. You will find a block like
```
wallpapers:
	type:  "yasb.wallpapers.WallpapersWidget"
	options:
		label:  "<span>\udb83\ude09</span>"
		image_path:  "$HOME\\Pictures\\Wallpapers"  # Example path to folder with images
		change_automatically:  false  # Automatically change wallpaper
		update_interval:  60  # If change_automatically is true, update interval in seconds
		gallery:
			enabled:  true
			blur:  true
			image_width:  220
			image_per_page:  8
			show_buttons:  true
			orientation:  "portrait"
			image_spacing:  8
			lazy_load:  true
			lazy_load_delay:  80
			lazy_load_fadein:  400
			image_corner_radius:  20
			enable_cache:  true
		run_after:
			- "pwsh -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $HOME\\scripts\\Update-WalTheme.ps1 -Silent"
			- "pwsh -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $HOME\\scripts\\Update-GlazeColors.ps1 -Silent"
```

As .yaml files are not able to resolve environment variables like ``$HOME`` on their own, you will need to change these three lines so that they reflect your home directory path:

``image_path:  "$HOME\\Pictures\\Wallpapers"``

``- "pwsh -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $HOME\\scripts\\Update-WalTheme.ps1 -Silent"``

``- "pwsh -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $HOME\\scripts\\Update-GlazeColors.ps1 -Silent"``


## Setting up

Inside of your PowerShell profile there is also this part here:

**`$ompTheme =  "distrous-windows-11"`** 

This is where you can change your Oh My Posh prompt theme. You can choose one of the preinstalled posh-wal templates in **`\.config\wal\templates`**, which change color based on your wallpaper, or one of the default static themes in **`\.config\oh-my-posh\themes`**. The idea is that you would only need to change the name of the theme inside of the variable **`$ompTheme`**, and the internal logic that follows would take charge and deal with the details, choosing the color-changing posh-wal theme by default and only selecting the static theme if no wal-compatible template with that name has been found, but in the case that something breaks or you want to install or make your own custom themes, you need to know how Pywal (or Winwal) communicates with Oh My Posh:

Inside of **`\.config\wal\templates`** there are a few files, all of them named **`posh-wal-THEME.omp.json`**. These are not the actual themes, they are instead templates that Pywal/Winwal transforms into usable Oh My Posh themes, taking the color palette that your chosen backend generates whenever you run the command **`Update-WalTheme`**.  By default, Winwal uses wal as a backend, which requires ImageMagick, one of the components installed by the install script. Inside of YASB configuration file, the wallpaper widget is set to call the script in **`\scripts\Update-WalTheme.ps1`**, which runs **`Update-WalTheme -Backend haishoku`**, whenever the wallpaper is changed. If you want a different color palette from the same wallpaper, you can edit this script to try out different backends. The install script provides you with **`wal`**, **`haishoku`**, **`colorz`** and **`colorthief`**. 

You can run the command in the terminal directly, or you can trigger it through a wallpaper change. Whenever you run it, Winwal will generate a color palette and a set of custom Oh My Posh themes based on the templates inside of the template folder. These custom themes and colors will appear in the **`\.cache\wal`** folder inside of your home directory. If you are having problems when installing a custom wal template, the first thing you should do is deleting the **`\.cache`** folder and running **`Update-WalTheme`** so it generates again, taking the new templates into consideration. You will need to run **`Update-WalTheme`** or change your wallpaper once after installation as well, so that the **`\.cache`** folder generates.

## WindHawk mods and settings
- Taskbar height and icon size
```
{"TaskbarHeight":62,"IconSize":30,"TaskbarButtonWidth":48,"IconSizeSmall":16,"TaskbarButtonWidthSmall":32}
```

- Translucent Windows
```
{"RenderingMod.ThemeBackground":1,"RenderingMod.SysColors":1,"RenderingMod.AccentColorControls":1,"type":"acrylicblur","AccentBlurBehind":"3A232323","FlyoutsEffects":1,"ImmersiveDarkTitle":1,"ExtendFrame":1,"CornerOption":"default","RainbowSpeed":1,"TitlebarColor.ColorTitlebar":0,"TitlebarColor.RainbowTitlebar":0,"TitlebarColor.titlerbarstyles_active":"FF0000","TitlebarColor.titlerbarstyles_inactive":"00FFFF","TitlebarTextColor.ColorTitlebarText":0,"TitlebarTextColor.RainbowTextColor":0,"TitlebarTextColor.titlerbarcolorstyles_active":"FF0000","TitlebarTextColor.titlerbarcolorstyles_inactive":"00FFFF","BorderColor.ColorBorder":0,"BorderColor.RainbowBorder":0,"BorderColor.borderstyles_active":"FF0000","BorderColor.borderstyles_inactive":"00FFFF","RuledPrograms[0].target":"mspaint.exe","RuledPrograms[0].RenderingMod.ThemeBackground":0,"RuledPrograms[0].RenderingMod.AccentColorControls":0,"RuledPrograms[0].type":"none","RuledPrograms[0].AccentBlurBehind":"3A232323","RuledPrograms[0].ImmersiveDarkTitle":0,"RuledPrograms[0].ExtendFrame":1,"RuledPrograms[0].CornerOption":"default","RuledPrograms[0].RainbowSpeed":1,"RuledPrograms[0].TitlebarColor.ColorTitlebar":0,"RuledPrograms[0].TitlebarColor.RainbowTitlebar":0,"RuledPrograms[0].TitlebarColor.titlerbarstyles_active":"FF0000","RuledPrograms[0].TitlebarColor.titlerbarstyles_inactive":"00FFFF","RuledPrograms[0].TitlebarTextColor.ColorTitlebarText":0,"RuledPrograms[0].TitlebarTextColor.RainbowTextColor":0,"RuledPrograms[0].TitlebarTextColor.titlerbarcolorstyles_active":"FF0000","RuledPrograms[0].TitlebarTextColor.titlerbarcolorstyles_inactive":"00FFFF","RuledPrograms[0].BorderColor.ColorBorder":0,"RuledPrograms[0].BorderColor.RainbowBorder":0,"RuledPrograms[0].BorderColor.borderstyles_active":"FF0000","RuledPrograms[0].BorderColor.borderstyles_inactive":"00FFFF"}
```

- Windows 11 File Explorer Styler
```
{"theme":"AddressSearchOnly","backgroundTranslucentEffect":"","backgroundTranslucentEffectRegion":"entireWindow","styleConstants[0]":"","controlStyles[0].target":"","controlStyles[0].styles[0]":"","themeResourceVariables[0]":"","explorerFrameContainerHeight":0,"xamlDiagnosticsHandling":"alert"}
```

- Windows 11 Notification Center Styler
```
{"theme":"TranslucentShell","controlStyles[0].target":"","controlStyles[0].styles[0]":"","styleConstants[0]":"","themeResourceVariables[0]":""}
```

- Windows 11 Start Menu Styler
```
{"theme":"TranslucentStartMenu","disableNewStartMenuLayout":"1","styleConstants[0]":"","controlStyles[0].target":"","controlStyles[0].styles[0]":"","themeResourceVariables[0]":"","webContentStyles[0].target":"","webContentStyles[0].styles[0]":"","webContentCustomJs":""}
```

- Windows 11 Taskbar Styler
```
{"theme":"DockLike","styleConstants[0]":"","controlStyles[0].target":"Taskbar.TaskbarFrame > Grid#RootGrid","controlStyles[0].styles[0]":"Margin=0,1,0,11","themeResourceVariables[0]":"","xamlDiagnosticsHandling":"alert","controlStyles[0].styles[1]":"CornerRadius=8","controlStyles[1].target":"Grid#SystemTrayFrameGrid","controlStyles[1].styles[0]":"Margin=8,1,8,0"}
```
