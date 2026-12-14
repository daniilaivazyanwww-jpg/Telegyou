package org.telegram.ui;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.telegram.messenger.AndroidUtilities;
import org.telegram.messenger.MessagesController;
import org.telegram.messenger.TelegyouDeletedArchive;
import org.telegram.messenger.TelegyouExpressive;
import org.telegram.messenger.TelegyouLang;
import org.telegram.messenger.TelegyouTheme;
import org.telegram.tgnet.TLRPC;
import org.telegram.ui.ActionBar.AlertDialog;
import org.telegram.ui.ActionBar.Theme;

import java.util.ArrayList;
import java.util.HashSet;

/** Telegyou: детальная настройка архива и уведомлений об удалённых/изменённых сообщениях. */
public class TelegyouArchiveSettingsFragment extends TelegyouPage {

    private int seenVer;

    private interface Get {
        boolean get(boolean edit, int kind);
    }

    private interface Set {
        void set(boolean edit, int kind, boolean on);
    }

    private static class Box extends View {
        private boolean on;
        private final boolean inDialog;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path check = new Path();
        private final RectF r = new RectF();

        Box(Context c, boolean on, boolean inDialog) {
            super(c);
            this.on = on;
            this.inDialog = inDialog;
        }

        void set(boolean v) {
            on = v;
            invalidate();
        }

        @Override
        protected void onDraw(Canvas canvas) {
            boolean dark = Theme.isCurrentThemeDark();
            boolean m3 = TelegyouExpressive.design();
            float s = Math.min(getWidth(), getHeight());
            float cx = getWidth() / 2f, cy = getHeight() / 2f, h = s / 2f - AndroidUtilities.dp(1);
            r.set(cx - h, cy - h, cx + h, cy + h);
            float rad = AndroidUtilities.dp(7);
            if (on) {
                p.setStyle(Paint.Style.FILL);
                p.setColor(m3 ? TelegyouExpressive.m3Accent(dark) : TelegyouTheme.accent());
                canvas.drawRoundRect(r, rad, rad, p);
                p.setStyle(Paint.Style.STROKE);
                p.setStrokeWidth(AndroidUtilities.dpf2(2.2f));
                p.setStrokeCap(Paint.Cap.ROUND);
                p.setStrokeJoin(Paint.Join.ROUND);
                p.setColor(m3 ? TelegyouExpressive.onM3Accent(dark) : TelegyouTheme.onAccent());
                check.reset();
                check.moveTo(cx - h * 0.45f, cy + h * 0.02f);
                check.lineTo(cx - h * 0.1f, cy + h * 0.38f);
                check.lineTo(cx + h * 0.5f, cy - h * 0.34f);
                canvas.drawPath(check, p);
            } else {
                p.setStyle(Paint.Style.STROKE);
                p.setStrokeWidth(AndroidUtilities.dpf2(2f));
                int strokeCol;
                if (m3) {
                    strokeCol = TelegyouExpressive.onSurfaceVariant(dark);
                } else if (inDialog) {
                    strokeCol = Theme.getColor(Theme.key_dialogTextGray2);
                } else {
                    strokeCol = 0x99FFFFFF;
                }
                p.setColor(strokeCol);
                canvas.drawRoundRect(r, rad, rad, p);
            }
        }
    }

    @Override
    protected String pageTitle() {
        return TelegyouLang.t("Настройки архива");
    }

    @Override
    public void onResume() {
        super.onResume();
        if (seenVer != TelegyouDeletedArchive.configVersion) {
            rebuild();
        }
    }

    private View cell(Context c, final boolean edit, final int kind, final Get g, final Set s) {
        final Box b = new Box(c, g.get(edit, kind), false);
        FrameLayout h = new FrameLayout(c);
        h.addView(b, new FrameLayout.LayoutParams(TelegyouUi.dp(26), TelegyouUi.dp(26), Gravity.CENTER));
        h.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                boolean now = !g.get(edit, kind);
                s.set(edit, kind, now);
                b.set(now);
                TelegyouUi.tick(v);
                rebuild();
            }
        });
        return h;
    }

    private LinearLayout.LayoutParams col() {
        return new LinearLayout.LayoutParams(0, TelegyouUi.dp(52), 1f);
    }

    private TextView colHeader(Context c, String label, final boolean editCol, final Get g, final Set s) {
        TextView h = TelegyouUi.text(c, label, 13.5f, 0x99FFFFFF, true);
        h.setGravity(Gravity.CENTER);
        h.setPadding(TelegyouUi.dp(4), TelegyouUi.dp(8), TelegyouUi.dp(4), TelegyouUi.dp(8));
        h.setBackground(TelegyouUi.round(0x00000000, 12));
        h.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                boolean allTrue = g.get(editCol, 0) && g.get(editCol, 1) && g.get(editCol, 2);
                boolean target = !allTrue;
                for (int k = 0; k < 3; k++) {
                    s.set(editCol, k, target);
                }
                TelegyouUi.tick(v);
                rebuild();
            }
        });
        return h;
    }

    private View grid(Context c, final Get g, final Set s) {
        LinearLayout card = TelegyouUi.card(c);
        LinearLayout head = new LinearLayout(c);
        head.setOrientation(LinearLayout.HORIZONTAL);
        head.setGravity(Gravity.CENTER_VERTICAL);
        head.setPadding(TelegyouUi.dp(20), TelegyouUi.dp(6), TelegyouUi.dp(8), TelegyouUi.dp(2));
        head.addView(new View(c), new LinearLayout.LayoutParams(0, 1, 1.6f));
        head.addView(colHeader(c, TelegyouLang.t("Удалённые"), false, g, s), new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        head.addView(colHeader(c, TelegyouLang.t("Изменённые"), true, g, s), new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        card.addView(head);
        String[] names = {"Личные чаты", "Группы", "Каналы"};
        for (int k = 0; k < 3; k++) {
            LinearLayout row = new LinearLayout(c);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.setGravity(Gravity.CENTER_VERTICAL);
            row.setPadding(TelegyouUi.dp(20), 0, TelegyouUi.dp(8), 0);
            TextView t = TelegyouUi.text(c, TelegyouLang.t(names[k]), 16, 0xFFFFFFFF, true);
            t.setSingleLine(true);
            t.setEllipsize(android.text.TextUtils.TruncateAt.END);
            row.addView(t, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1.6f));
            row.addView(cell(c, false, k, g, s), col());
            row.addView(cell(c, true, k, g, s), col());
            card.addView(row);
            if (k < 2) {
                card.addView(TelegyouUi.divider(c));
            }
        }
        return card;
    }

    private View presetChip(Context c, String label, boolean on, final int mode) {
        boolean dark = Theme.isCurrentThemeDark();
        int onCol = TelegyouExpressive.design() ? TelegyouExpressive.onM3Accent(dark) : TelegyouTheme.onAccent();
        TextView t = TelegyouUi.text(c, label, 13.5f, 0xFFFFFFFF, on);
        if (on) {
            t.setTextColor(onCol);
            t.setBackground(TelegyouUi.accentGrad(999));
        } else {
            t.setBackground(TelegyouUi.glass(999));
        }
        t.setGravity(Gravity.CENTER);
        t.setSingleLine(true);
        t.setPadding(TelegyouUi.dp(14), TelegyouUi.dp(9), TelegyouUi.dp(14), TelegyouUi.dp(9));
        t.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                for (int k = 0; k < 3; k++) {
                    TelegyouDeletedArchive.setSaveOn(false, k, mode == 0 || mode == 1);
                    TelegyouDeletedArchive.setSaveOn(true, k, mode == 0 || mode == 2);
                }
                TelegyouUi.tick(v);
                rebuild();
            }
        });
        TelegyouUi.press(t);
        return t;
    }

    private View presetsRow(Context c) {
        boolean allOn = true, onlyDel = true, onlyEdit = true;
        for (int k = 0; k < 3; k++) {
            boolean sd = TelegyouDeletedArchive.saveOn(false, k);
            boolean se = TelegyouDeletedArchive.saveOn(true, k);
            if (!sd || !se) {
                allOn = false;
            }
            if (!sd || se) {
                onlyDel = false;
            }
            if (sd || !se) {
                onlyEdit = false;
            }
        }
        HorizontalScrollView hsv = new HorizontalScrollView(c);
        hsv.setHorizontalScrollBarEnabled(false);
        hsv.setOverScrollMode(View.OVER_SCROLL_NEVER);
        LinearLayout row = new LinearLayout(c);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setPadding(TelegyouUi.dp(16), 0, TelegyouUi.dp(16), TelegyouUi.dp(10));
        LinearLayout.LayoutParams lp1 = TelegyouKit.wrap();
        lp1.rightMargin = TelegyouUi.dp(8);
        row.addView(presetChip(c, TelegyouLang.t("Всё"), allOn, 0), lp1);
        LinearLayout.LayoutParams lp2 = TelegyouKit.wrap();
        lp2.rightMargin = TelegyouUi.dp(8);
        row.addView(presetChip(c, TelegyouLang.t("Только удалённые"), onlyDel, 1), lp2);
        row.addView(presetChip(c, TelegyouLang.t("Только изменённые"), onlyEdit, 2), TelegyouKit.wrap());
        hsv.addView(row);
        return hsv;
    }

    private static String kindLabel(int kind) {
        if (kind == TelegyouDeletedArchive.KIND_CHANNEL) {
            return "Канал";
        }
        if (kind == TelegyouDeletedArchive.KIND_GROUP) {
            return "Группа";
        }
        return "Личный чат";
    }

    private View forcedRow(Context c, final long id, String title, int kind) {
        LinearLayout row = new LinearLayout(c);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setMinimumHeight(TelegyouUi.dp(54));
        row.setPadding(TelegyouUi.dp(20), TelegyouUi.dp(12), TelegyouUi.dp(18), TelegyouUi.dp(12));
        LinearLayout col = new LinearLayout(c);
        col.setOrientation(LinearLayout.VERTICAL);
        TextView tv = TelegyouUi.text(c, title, 16, 0xFFFFFFFF, true);
        tv.setSingleLine(true);
        tv.setEllipsize(android.text.TextUtils.TruncateAt.END);
        col.addView(tv);
        TextView sub = TelegyouUi.text(c, TelegyouLang.t(kindLabel(kind)), 12.5f, 0x88FFFFFF, false);
        sub.setPadding(0, TelegyouUi.dp(2), 0, 0);
        col.addView(sub);
        row.addView(col, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        boolean dark = Theme.isCurrentThemeDark();
        int acc = TelegyouExpressive.design() ? TelegyouExpressive.m3Accent(dark) : TelegyouTheme.accent();
        TextView rm = TelegyouUi.text(c, TelegyouLang.t("убрать"), 13.5f, acc, true);
        rm.setTextColor(acc);
        rm.setPadding(TelegyouUi.dp(10), TelegyouUi.dp(6), TelegyouUi.dp(4), TelegyouUi.dp(6));
        row.addView(rm, TelegyouKit.wrap());
        row.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                TelegyouDeletedArchive.setChatForced(currentAccount, id, false);
                TelegyouUi.tick(v);
                rebuild();
            }
        });
        return row;
    }

    @Override
    protected void build(final Context c, LinearLayout list) {
        seenVer = TelegyouDeletedArchive.configVersion;

        LinearLayout master = TelegyouUi.card(c);
        master.addView(new TelegyouUi.SwitchRow(c,
                TelegyouLang.t("Сообщения об удалённых и изменённых"),
                TelegyouLang.t("Общий переключатель уведомлений. Чаты из списка ниже присылают уведомления всегда."),
                TelegyouDeletedArchive.notifyEnabled(), new TelegyouUi.OnBool() {
                    @Override
                    public void on(boolean v) {
                        TelegyouDeletedArchive.setNotifyEnabled(v);
                    }
                }));
        TelegyouKit.add(list, master, 0);

        list.addView(TelegyouUi.section(c, TelegyouLang.t("Что сохранять в архив")));
        TelegyouKit.add(list, presetsRow(c), 0);
        TelegyouKit.add(list, grid(c, new Get() {
            @Override
            public boolean get(boolean edit, int kind) {
                return TelegyouDeletedArchive.saveOn(edit, kind);
            }
        }, new Set() {
            @Override
            public void set(boolean edit, int kind, boolean on) {
                TelegyouDeletedArchive.setSaveOn(edit, kind, on);
            }
        }), 0);

        list.addView(TelegyouUi.section(c, TelegyouLang.t("О чём уведомлять")));
        TelegyouKit.add(list, grid(c, new Get() {
            @Override
            public boolean get(boolean edit, int kind) {
                return TelegyouDeletedArchive.notifyOn(edit, kind);
            }
        }, new Set() {
            @Override
            public void set(boolean edit, int kind, boolean on) {
                TelegyouDeletedArchive.setNotifyOn(edit, kind, on);
            }
        }), 0);

        list.addView(TelegyouUi.section(c, TelegyouLang.t("Всегда уведомлять из этих чатов")));
        LinearLayout chats = TelegyouUi.card(c);
        final ArrayList<Long> forced = TelegyouDeletedArchive.forcedChats();
        if (forced.isEmpty()) {
            TextView none = TelegyouUi.text(c, TelegyouLang.t("Чатов нет"), 15, 0x80FFFFFF, false);
            none.setPadding(TelegyouUi.dp(20), TelegyouUi.dp(16), TelegyouUi.dp(20), TelegyouUi.dp(16));
            chats.addView(none);
            chats.addView(TelegyouUi.divider(c));
        }
        for (final Long id : forced) {
            String title = TelegyouDeletedArchive.forcedChatTitle(currentAccount, id);
            int kind = TelegyouDeletedArchive.kindOf(currentAccount, id);
            chats.addView(forcedRow(c, id, title, kind));
            chats.addView(TelegyouUi.divider(c));
        }
        chats.addView(TelegyouUi.arrowRow(c, TelegyouLang.t("Выбрать чаты"), "", new TelegyouUi.OnClick() {
            @Override
            public void run() {
                pickChats(c);
            }
        }));
        TelegyouKit.add(list, chats, 0);
        list.addView(TelegyouUi.note(c, TelegyouLang.t("Также включить уведомления для чата можно в меню ⋮ внутри самого чата.")));
    }

    private void pickChats(final Context c) {
        final ArrayList<Long> ids = new ArrayList<>();
        final ArrayList<boolean[]> checkedStates = new ArrayList<>();
        final ArrayList<View> rowViews = new ArrayList<>();
        final ArrayList<String> rowTitles = new ArrayList<>();

        LinearLayout wrap = new LinearLayout(c);
        wrap.setOrientation(LinearLayout.VERTICAL);
        wrap.setPadding(TelegyouUi.dp(8), TelegyouUi.dp(4), TelegyouUi.dp(8), 0);

        EditText search = new EditText(c);
        search.setHint(TelegyouLang.t("Поиск чата..."));
        search.setSingleLine(true);
        search.setTextSize(TypedValue.COMPLEX_UNIT_DIP, 15);
        search.setTextColor(Theme.getColor(Theme.key_dialogTextBlack));
        search.setHintTextColor(Theme.getColor(Theme.key_dialogTextGray2));
        boolean dark = Theme.isCurrentThemeDark();
        int searchBg = TelegyouExpressive.design()
                ? TelegyouExpressive.surfaceContainer(dark)
                : (dark ? 0x22FFFFFF : 0x10000000);
        search.setBackground(Theme.createRoundRectDrawable(TelegyouUi.dp(16), searchBg));
        search.setPadding(TelegyouUi.dp(14), TelegyouUi.dp(10), TelegyouUi.dp(14), TelegyouUi.dp(10));
        LinearLayout.LayoutParams slp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        slp.setMargins(TelegyouUi.dp(12), TelegyouUi.dp(4), TelegyouUi.dp(12), TelegyouUi.dp(8));
        wrap.addView(search, slp);

        LinearLayout listBox = new LinearLayout(c);
        listBox.setOrientation(LinearLayout.VERTICAL);

        HashSet<Long> seen = new HashSet<>();
        ArrayList<Long> candIds = new ArrayList<>();
        ArrayList<String> candNames = new ArrayList<>();

        for (Long fid : TelegyouDeletedArchive.forcedChats()) {
            if (fid != null && fid != 0 && seen.add(fid)) {
                candIds.add(fid);
                candNames.add(TelegyouDeletedArchive.forcedChatTitle(currentAccount, fid));
            }
        }
        try {
            ArrayList<TLRPC.Dialog> all = MessagesController.getInstance(currentAccount).getAllDialogs();
            for (TLRPC.Dialog d : all) {
                if (d == null || d.id == 0 || candIds.size() >= 300) {
                    continue;
                }
                if (seen.contains(d.id)) {
                    continue;
                }
                String name = TelegyouDeletedArchive.nameOf(currentAccount, d.id);
                if (name == null || name.isEmpty()) {
                    continue;
                }
                seen.add(d.id);
                candIds.add(d.id);
                candNames.add(name);
            }
        } catch (Throwable ignored) {
        }

        for (int i = 0; i < candIds.size(); i++) {
            final long did = candIds.get(i);
            final String name = candNames.get(i);
            final int kind = TelegyouDeletedArchive.kindOf(currentAccount, did);
            final boolean[] st = new boolean[]{TelegyouDeletedArchive.chatForced(did)};
            final Box box = new Box(c, st[0], true);

            LinearLayout row = new LinearLayout(c);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.setGravity(Gravity.CENTER_VERTICAL);
            row.setMinimumHeight(TelegyouUi.dp(50));
            row.setPadding(TelegyouUi.dp(14), TelegyouUi.dp(8), TelegyouUi.dp(14), TelegyouUi.dp(8));

            FrameLayout boxHolder = new FrameLayout(c);
            boxHolder.addView(box, new FrameLayout.LayoutParams(TelegyouUi.dp(24), TelegyouUi.dp(24), Gravity.CENTER));
            LinearLayout.LayoutParams bhp = new LinearLayout.LayoutParams(TelegyouUi.dp(32), TelegyouUi.dp(32));
            bhp.rightMargin = TelegyouUi.dp(12);
            row.addView(boxHolder, bhp);

            LinearLayout col = new LinearLayout(c);
            col.setOrientation(LinearLayout.VERTICAL);
            TextView tv = new TextView(c);
            tv.setText(name);
            tv.setTextSize(TypedValue.COMPLEX_UNIT_DIP, 15.5f);
            tv.setTypeface(org.telegram.messenger.AndroidUtilities.bold());
            tv.setSingleLine(true);
            tv.setEllipsize(android.text.TextUtils.TruncateAt.END);
            tv.setTextColor(Theme.getColor(Theme.key_dialogTextBlack));
            col.addView(tv);

            TextView sub = new TextView(c);
            sub.setText(TelegyouLang.t(kindLabel(kind)));
            sub.setTextSize(TypedValue.COMPLEX_UNIT_DIP, 12.5f);
            sub.setTextColor(Theme.getColor(Theme.key_dialogTextGray2));
            col.addView(sub);

            row.addView(col, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            row.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    st[0] = !st[0];
                    box.set(st[0]);
                    TelegyouUi.tick(v);
                }
            });

            listBox.addView(row, TelegyouUi.matchWrap());
            ids.add(did);
            checkedStates.add(st);
            rowViews.add(row);
            rowTitles.add(name.toLowerCase(java.util.Locale.ROOT));
        }

        search.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                String q = s == null ? "" : s.toString().trim().toLowerCase(java.util.Locale.ROOT);
                for (int i = 0; i < rowViews.size(); i++) {
                    boolean match = q.isEmpty() || rowTitles.get(i).contains(q);
                    rowViews.get(i).setVisibility(match ? View.VISIBLE : View.GONE);
                }
            }

            @Override
            public void afterTextChanged(Editable s) {
            }
        });

        ScrollView sv = new ScrollView(c);
        sv.addView(listBox, TelegyouUi.matchWrap());
        wrap.addView(sv, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, TelegyouUi.dp(340)));

        AlertDialog.Builder b = new AlertDialog.Builder(c);
        b.setTitle(TelegyouLang.t("Добавить чаты"));
        b.setView(wrap);
        b.setPositiveButton(TelegyouLang.t("Готово"), new AlertDialog.OnButtonClickListener() {
            @Override
            public void onClick(AlertDialog dialog, int which) {
                for (int i = 0; i < ids.size(); i++) {
                    TelegyouDeletedArchive.setChatForced(currentAccount, ids.get(i), checkedStates.get(i)[0]);
                }
                rebuild();
            }
        });
        b.setNegativeButton(TelegyouLang.t("Отмена"), null);
        showDialog(b.create());
    }
}
