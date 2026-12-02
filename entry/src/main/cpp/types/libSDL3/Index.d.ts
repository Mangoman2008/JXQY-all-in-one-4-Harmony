import { abilityAccessCtrl, UIAbility } from '@kit.AbilityKit';
import pointer from '@ohos.multimodalInput.pointer';
import { inputMethod } from '@kit.IMEKit';

export const provideArkTSObjects: (ability: UIAbility, atManager: abilityAccessCtrl.AtManager, locale: object, setPointerVisibleSync: (visible: boolean) => void, inputMethodController: inputMethod.InputMethodController) => void;
