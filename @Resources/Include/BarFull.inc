; ============================================================
;  TornStatus - full width layout (BarFull.inc)
;  Icons plus numeric values. Used by the Auto, Medium and Large bars.
;  UTF-16 LE: this file contains emoji.
; ============================================================

[Variables]
XSync=16
XEvents=52
XMessages=71
XNerve=155
XEnergy=242
XDrug=333
XMed=417
XBoost=501
XLife=613
XHappy=725
@IncludeCommon=#@#Include\BarCommon.inc

[StyleValue]
Y=(Round(8 * #Scale#))
StringAlign=Left
FontFace=#FontMono#
FontSize=(Round(8.5 * #Scale#))
InlineSetting=Weight | 600
AntiAlias=1
SolidColor=0,0,0,1
DynamicVariables=1

[MeterStatusNerveVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XNerve# - 10) * #Scale#))
FontColor=#TextWhite#
Text=#NerveText#
ToolTipText=#NerveTooltip#
LeftMouseUpAction=["https://www.torn.com/crimes.php"]

[MeterStatusEnergyVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XEnergy# - 10) * #Scale#))
FontColor=#TextWhite#
Text=#EnergyText#
ToolTipText=#EnergyTooltip#
LeftMouseUpAction=["https://www.torn.com/gym.php"]

[MeterStatusDrugVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XDrug# - 10) * #Scale#))
FontColor=#DrugValColor#
Text=#DrugTime#
ToolTipText=#DrugTooltip#
LeftMouseUpAction=["#DrugLink#"]

[MeterStatusMedVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XMed# - 10) * #Scale#))
FontColor=#MedValColor#
Text=#MedTime#
ToolTipText=#MedTooltip#
LeftMouseUpAction=["https://www.torn.com/item.php"]

[MeterStatusBoostVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XBoost# - 10) * #Scale#))
FontColor=#BoostValColor#
Text=#BoostTime#
ToolTipText=#BoostTooltip#
LeftMouseUpAction=["https://www.torn.com/factions.php?step=your#/tab=armory"]

; --- LIFE & HAPPY (full width bars only) ---
[MeterStatusLifeIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XLife# * #Scale#))
FontColor=#LifeStatusColor#
Text=❤
ToolTipText=#LifeTooltip#
LeftMouseUpAction=["https://www.torn.com/item.php"]

[MeterStatusLifeVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XLife# - 10) * #Scale#))
FontColor=#TextWhite#
Text=#LifeText#
ToolTipText=#LifeTooltip#
LeftMouseUpAction=["https://www.torn.com/item.php"]

[MeterStatusHappyIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XHappy# * #Scale#))
FontColor=#HappyStatusColor#
Text=😊
ToolTipText=#HappyTooltip#
LeftMouseUpAction=["https://www.torn.com/item.php"]

[MeterStatusHappyVal]
Meter=String
MeterStyle=StyleValue
X=(#Width# - Round((#XHappy# - 10) * #Scale#))
FontColor=#TextWhite#
Text=#HappyText#
ToolTipText=#HappyTooltip#
LeftMouseUpAction=["https://www.torn.com/item.php"]
