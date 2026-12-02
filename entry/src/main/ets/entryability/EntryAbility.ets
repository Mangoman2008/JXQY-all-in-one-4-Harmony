import { abilityAccessCtrl, AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { i18n } from '@kit.LocalizationKit';
import { inputMethod } from '@kit.IMEKit';
import pointer from '@ohos.multimodalInput.pointer';
import fs from '@ohos.file.fs';
import sdl from 'libSDL3.so';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'JXQY/STARTUP', '%{public}s', 'Installing game assets from rawfile.');
    this.installGameAssets();
    hilog.info(DOMAIN, 'SDL/STARTUP', '%{public}s', 'Handing control from ArkTS to native SDL.');
    try {
      sdl.provideArkTSObjects(this, abilityAccessCtrl.createAtManager(), i18n.System, pointer.setPointerVisibleSync, inputMethod.getController());
    } catch (e) {
      hilog.error(DOMAIN, 'SDL/STARTUP', '%{public}s', 'Exception thrown! App will not start.');
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'JXQY', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'JXQY', '%{public}s', 'Ability onWindowStageCreate');
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'JXQY', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'JXQY', '%{public}s', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'JXQY', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'JXQY', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'JXQY', '%{public}s', 'Ability onBackground');
  }

  /**
   * 首次启动时将 rawfile 中的 assets/ 引导资源复制到 filesDir/assets/。
   * 游戏引擎通过 std::filesystem 读取 filesDir 下的文件系统路径。
   */
  // rawfile 内嵌套目录在部分设备上无法通过 getRawFileListSync 枚举，
  // 这里使用构建期固定的资源清单逐一复制。
  private static readonly ASSET_MANIFEST: Array<string> = [
    'assets/resources.ini',
    'assets/engine/config/logo.png',
    'assets/engine/font/README.md',
    'assets/engine/font/font.ttf',
    'assets/engine/font/fonts.ini',
    'assets/engine/font/founder-libian.ttf',
    'assets/engine/font/ofl.txt',
    'assets/engine/image/ui/resource_select/background.png',
    'assets/engine/image/ui/resource_select/item.png',
    'assets/engine/image/ui/resource_select/item_selected.png',
  ];

  private installGameAssets(): void {
    // 必须使用应用级 filesDir（与 C++ OH_AbilityRuntime_ApplicationContextGetFilesDir 一致）；
    // UIAbility 的 context.filesDir 是模块级（haps/entry/files），两者不同。
    const filesRoot = this.context.getApplicationContext().filesDir;
    const destRoot = filesRoot + '/assets';
    try {
      if (fs.accessSync(destRoot + '/resources.ini')) {
        hilog.info(DOMAIN, 'JXQY/ASSETS', '%{public}s', 'Assets already installed, skipping copy.');
        return;
      }
    } catch (e) {
      // fall through and install
    }
    let copied = 0;
    for (const relPath of EntryAbility.ASSET_MANIFEST) {
      try {
        const destPath = filesRoot + '/' + relPath;
        const destDir = destPath.substring(0, destPath.lastIndexOf('/'));
        this.ensureDir(destDir);
        const data = this.context.resourceManager.getRawFileContentSync(relPath);
        const file = fs.openSync(destPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
        fs.writeSync(file.fd, data.buffer);
        fs.closeSync(file);
        copied++;
      } catch (e) {
        hilog.error(DOMAIN, 'JXQY/ASSETS', 'Failed to copy %{public}s: %{public}s', relPath, JSON.stringify(e));
      }
    }
    if (copied === EntryAbility.ASSET_MANIFEST.length) {
      hilog.info(DOMAIN, 'JXQY/ASSETS', '%{public}s', 'Assets installed successfully.');
    } else {
      hilog.error(DOMAIN, 'JXQY/ASSETS', 'Assets install incomplete: %{public}d/%{public}d',
        copied, EntryAbility.ASSET_MANIFEST.length);
    }
  }

  private ensureDir(dirPath: string): void {
    const parts = dirPath.split('/');
    let current = '';
    for (let i = 0; i < parts.length; i++) {
      const part = parts[i];
      if (part.length === 0) {
        current = '/';
        continue;
      }
      current = (current.length > 0 && current !== '/') ? current + '/' + part : current + part;
      try {
        if (!fs.accessSync(current)) {
          fs.mkdirSync(current);
        }
      } catch (e) {
        // 已存在或并发创建：忽略
      }
    }
  }
}
