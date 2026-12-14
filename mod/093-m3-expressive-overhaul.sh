#!/bin/bash
# Telegyou: полный Material 3 Expressive по всему приложению
# (тумблеры с галочкой, split-track слайдеры, чипы папок, капсула поиска, PIN-клавиатура,
# настройки Telegram, списки, меню, диалоги, bottom sheets, приветственный экран, вход, 56dp squircle FAB).
set -e
python3 - <<'PY'
B = "TMessagesProj/src/main/java/org/telegram/ui/"


def patch_once(rel, marker, old, new, label):
    p = B + rel
    s = open(p, encoding="utf-8").read()
    if marker in s:
        print("m3e: уже готов — " + label)
        return
    if s.count(old) != 1:
        raise SystemExit(f"ERROR m3e: якорь не найден ({label}, count={s.count(old)}) в {rel}")
    s = s.replace(old, new, 1)
    open(p, "w", encoding="utf-8").write(s)
    print("m3e: " + label)


# 1) ActionBarPopupWindowLayout: скругление 24dp и чистая тональная поверхность M3 без жёсткой рамки
patch_once(
    "ActionBar/ActionBarPopupWindow.java",
    "TelegyouExpressive.drawPopupBackground",
    "                    backgroundDrawable.setBounds(AndroidUtilities.rectTmp2);\n"
    "                    backgroundDrawable.draw(canvas);\n",
    "                    backgroundDrawable.setBounds(AndroidUtilities.rectTmp2);\n"
    "                    if (!org.telegram.messenger.TelegyouExpressive.drawPopupBackground(canvas, AndroidUtilities.rectTmp2, bgPaddings)) backgroundDrawable.draw(canvas); // telegyou:m3e\n",
    "ActionBarPopupWindow стилизован",
)

# 2) AlertDialog: скругление 28dp и тональный контейнер M3 Expressive (не трогает круглые спиннеры)
patch_once(
    "ActionBar/AlertDialog.java",
    "TelegyouExpressive.styleDialog",
    "                containerView.setBackground(shadowDrawable);\n\n"
    "                containerView.setOutlineProvider(ViewOutlineProviderImpl.boundsWithPaddingRoundRect(dp(8), dp(20)));\n",
    "                containerView.setBackground(shadowDrawable);\n"
    "                org.telegram.messenger.TelegyouExpressive.styleDialog(containerView, dp(8)); // telegyou:m3e\n\n"
    "                containerView.setOutlineProvider(ViewOutlineProviderImpl.boundsWithPaddingRoundRect(dp(8), dp(org.telegram.messenger.TelegyouExpressive.design() ? 28 : 20)));\n",
    "AlertDialog стилизован",
)

# 3) FragmentFloatingButton: настоящий 56dp squircle FAB (17dp) во всех экранах приложения
patch_once(
    "Components/FragmentFloatingButton.java",
    "TelegyouExpressive.createFabBackground",
    "            if (recolorBackground) {\n"
    "                if (color != themedBackgroundColor || pressedColor != themedBackgroundPressedColor) {\n"
    "                    themedBackgroundColor = color;\n"
    "                    themedBackgroundPressedColor = pressedColor;\n"
    "                    Theme.setSelectorDrawableColor(themedBackground, color, false);\n"
    "                    Theme.setSelectorDrawableColor(themedBackground, pressedColor, true);\n"
    "                    themedBackground.invalidateSelf();\n"
    "                }\n"
    "            } else {\n"
    "                themedBackgroundColor = color;\n"
    "                themedBackgroundPressedColor = pressedColor;\n"
    "                setBackground(themedBackground = Theme.createSimpleSelectorCircleDrawable(dp(48), color, pressedColor));\n"
    "            }\n",
    "            themedBackgroundColor = color;\n"
    "            themedBackgroundPressedColor = pressedColor;\n"
    "            setBackground(themedBackground = org.telegram.messenger.TelegyouExpressive.createFabBackground(this, dp(org.telegram.messenger.TelegyouExpressive.fabSizeDp()), color, pressedColor)); // telegyou:m3e\n",
    "FragmentFloatingButton squircle подключён",
)
patch_once(
    "Components/FragmentFloatingButton.java",
    "TelegyouExpressive.fabSizeDp()",
    "    public static FrameLayout.LayoutParams createDefaultLayoutParams() {\n"
    "        return LayoutHelper.createFrame(48, 48,\n",
    "    public static FrameLayout.LayoutParams createDefaultLayoutParams() {\n"
    "        int s = org.telegram.messenger.TelegyouExpressive.fabSizeDp();\n"
    "        return LayoutHelper.createFrame(s, s,\n",
    "FragmentFloatingButton размер 56dp",
)

# 4) DialogsActivity: squircle FAB
patch_once(
    "DialogsActivity.java",
    "TelegyouExpressive.styleFab",
    "        contentView.addView(floatingButton3, FragmentFloatingButton.createDefaultLayoutParams());\n",
    "        contentView.addView(floatingButton3, FragmentFloatingButton.createDefaultLayoutParams());\n"
    "        org.telegram.messenger.TelegyouExpressive.styleFab(floatingButton3); // telegyou:m3e\n",
    "DialogsActivity FAB стилизован",
)

# 5) RecyclerListView: секции 24dp + сегментированные карточки (24dp внешние / 5dp внутренние)
patch_once(
    "Components/RecyclerListView.java",
    "TelegyouExpressive.attachUniversalList",
    "        ThemeBind.listGlowColor(this, Theme.key_actionBarDefault, resourcesProvider);\n",
    "        ThemeBind.listGlowColor(this, Theme.key_actionBarDefault, resourcesProvider);\n"
    "        org.telegram.messenger.TelegyouExpressive.attachUniversalList(this); // telegyou:m3e\n",
    "RecyclerListView карточки подключены",
)
patch_once(
    "Components/RecyclerListView.java",
    "roundRadius = Math.max(roundRadius, dp(24))",
    "        this.sectionRadius = roundRadius;\n",
    "        if (org.telegram.messenger.TelegyouExpressive.design()) { roundRadius = Math.max(roundRadius, dp(24)); } // telegyou:m3e\n"
    "        this.sectionRadius = roundRadius;\n",
    "RecyclerListView радиус секций 24dp",
)

# 6) BottomSheet: тональный контейнер с верхним скруглением 28dp и точным отступом тени
patch_once(
    "ActionBar/BottomSheet.java",
    "TelegyouExpressive.styleSheet",
    "            containerView.setBackgroundDrawable(shadowDrawable);\n",
    "            containerView.setBackgroundDrawable(shadowDrawable);\n"
    "            org.telegram.messenger.TelegyouExpressive.styleSheet(containerView, backgroundPaddingLeft, backgroundPaddingTop); // telegyou:m3e\n",
    "BottomSheet стилизован",
)

# 7) IntroActivity: приветственный экран в стиле Material You / M3 Expressive
patch_once(
    "IntroActivity.java",
    "TelegyouExpressive.styleIntroButton",
    "        startMessagingButton.setPadding(dp(34), 0, dp(34), 0);\n",
    "        startMessagingButton.setPadding(dp(34), 0, dp(34), 0);\n"
    "        org.telegram.messenger.TelegyouExpressive.styleIntroButton(startMessagingButtonBackground, startMessagingButton); // telegyou:m3e\n",
    "IntroActivity стилизован",
)

# 8) LoginActivity: экран регистрации и входа (squircle FAB)
patch_once(
    "LoginActivity.java",
    "TelegyouExpressive.styleFab",
    "        floatingButton = new FragmentFloatingButton(context, resourceProvider);\n",
    "        floatingButton = new FragmentFloatingButton(context, resourceProvider);\n"
    "        org.telegram.messenger.TelegyouExpressive.styleFab(floatingButton); // telegyou:m3e\n",
    "LoginActivity стилизован",
)

# 9) Switch: переключатели Material 3 с расширяющимся кружком и галочкой внутри
patch_once(
    "Components/Switch.java",
    "TelegyouExpressive.drawM3Switch",
    "    protected void onDraw(Canvas canvas) {\n"
    "        if (getVisibility() != VISIBLE) {\n"
    "            return;\n"
    "        }\n",
    "    protected void onDraw(Canvas canvas) {\n"
    "        if (getVisibility() != VISIBLE) {\n"
    "            return;\n"
    "        }\n"
    "        if (iconDrawable == null && overrideColorProgress == 0 && org.telegram.messenger.TelegyouExpressive.drawM3Switch(this, canvas, getMeasuredWidth(), getMeasuredHeight(), progress, resourcesProvider != null ? resourcesProvider.isDark() : Theme.isCurrentThemeDark())) { return; } // telegyou:m3e\n",
    "Switch M3 с галочкой подключён",
)

# 10) SeekBarView: split-track слайдер M3 Expressive с вертикальной ручкой в зазоре
patch_once(
    "Components/SeekBarView.java",
    "TelegyouExpressive.drawM3Slider",
    "        float centerY = getMeasuredHeight() / 2f;\n"
    "        float left = selectorWidth / 2f, right = getMeasuredWidth() - selectorWidth / 2;\n",
    "        float centerY = getMeasuredHeight() / 2f;\n"
    "        float left = selectorWidth / 2f, right = getMeasuredWidth() - selectorWidth / 2;\n"
    "        if (!twoSided && bufferedProgress <= 0 && minProgress < 0 && org.telegram.messenger.TelegyouExpressive.drawM3Slider(canvas, left, right, centerY, left + thumbX, pressed)) { return; } // telegyou:m3e\n",
    "SeekBarView M3 split-track подключён",
)

# 11) FilterTabsView: индивидуальные таблетки-чипы M3 Expressive для папок чатов
patch_once(
    "Components/FilterTabsView.java",
    "TelegyouExpressive.drawFolderChips",
    "            final int y = listView.getTop() + listView.getMeasuredHeight() / 2 - dp(14);\n"
    "            selectorDrawable.setBounds((int) (indicatorX - dp(TAB_INTERNAL_PADDING) - add), y, (int) (indicatorX + indicatorWidth + dp(TAB_INTERNAL_PADDING) + add), y + dp(28));\n"
    "            selectorDrawable.setAlpha(31);\n"
    "            selectorDrawable.draw(canvas);\n",
    "            if (!org.telegram.messenger.TelegyouExpressive.drawFolderChips(canvas, listView, (int) indicatorX, (int) indicatorWidth, add, dp(TAB_INTERNAL_PADDING))) {\n"
    "                final int y = listView.getTop() + listView.getMeasuredHeight() / 2 - dp(14);\n"
    "                selectorDrawable.setBounds((int) (indicatorX - dp(TAB_INTERNAL_PADDING) - add), y, (int) (indicatorX + indicatorWidth + dp(TAB_INTERNAL_PADDING) + add), y + dp(28));\n"
    "                selectorDrawable.setAlpha(31);\n"
    "                selectorDrawable.draw(canvas);\n"
    "            } // telegyou:m3e\n",
    "FilterTabsView M3 чипы папок подключены",
)

# 12) FragmentSearchField: капсула поиска M3 Expressive (Hinted search bar)
patch_once(
    "Components/FragmentSearchField.java",
    "TelegyouExpressive.createSearchBackground",
    "        searchIcon.setColorFilter(getThemedColor(Theme.key_windowBackgroundWhiteBlackText, 0.6f), PorterDuff.Mode.MULTIPLY);\n"
    "        closeIcon.setColorFilter(getThemedColor(Theme.key_windowBackgroundWhiteBlackText, 0.6f), PorterDuff.Mode.MULTIPLY);\n",
    "        searchIcon.setColorFilter(getThemedColor(Theme.key_windowBackgroundWhiteBlackText, 0.6f), PorterDuff.Mode.MULTIPLY);\n"
    "        closeIcon.setColorFilter(getThemedColor(Theme.key_windowBackgroundWhiteBlackText, 0.6f), PorterDuff.Mode.MULTIPLY);\n"
    "        android.graphics.drawable.Drawable m3SearchBg = org.telegram.messenger.TelegyouExpressive.createSearchBackground(isDark, searchIcon, closeIcon); // telegyou:m3e\n"
    "        if (m3SearchBg != null) { bg = m3SearchBg; if (blurredBackgroundDrawable != null) blurredBackgroundDrawable.setRadius(dp(26)); }\n",
    "FragmentSearchField M3 капсула поиска подключена",
)

# 13) PasscodeView: клавиатура PIN-кода в стиле M3 Expressive (крупные тональные кружки и акцентные кнопки действий)
patch_once(
    "Components/PasscodeView.java",
    "TelegyouExpressive.surfaceContainerLow()",
    "            private void drawBackground(Canvas canvas) {\n",
    "            private void drawBackground(Canvas canvas) {\n"
    "                if (org.telegram.messenger.TelegyouExpressive.design()) { canvas.drawColor(org.telegram.messenger.TelegyouExpressive.surfaceContainerLow()); return; } // telegyou:m3e\n",
    "PasscodeView фон M3 подключён",
)
patch_once(
    "Components/PasscodeView.java",
    "TelegyouExpressive.stylePasscodeView",
    "        numbersTitleContainer.addView(subtitleView, LayoutHelper.createFrame(LayoutHelper.WRAP_CONTENT, LayoutHelper.WRAP_CONTENT, Gravity.TOP | Gravity.CENTER_HORIZONTAL, 0, 23, 0, 0));\n",
    "        numbersTitleContainer.addView(subtitleView, LayoutHelper.createFrame(LayoutHelper.WRAP_CONTENT, LayoutHelper.WRAP_CONTENT, Gravity.TOP | Gravity.CENTER_HORIZONTAL, 0, 23, 0, 0));\n"
    "        org.telegram.messenger.TelegyouExpressive.stylePasscodeView(null, titleView, subtitleView); // telegyou:m3e\n",
    "PasscodeView заголовки M3 подключены",
)
patch_once(
    "Components/PasscodeView.java",
    "TelegyouExpressive.stylePasscodeButton",
    "            frameLayout.setId(ids[a]);\n",
    "            frameLayout.setId(ids[a]);\n"
    "            org.telegram.messenger.TelegyouExpressive.stylePasscodeButton(frameLayout, a); // telegyou:m3e\n",
    "PasscodeView кнопки M3 подключены",
)
PY
