package org.unishelf.library;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.view.ViewGroup;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Optional MEGA account access through MEGA's HTTPS web client. Credentials stay with MEGA. */
public final class MegaActivity extends Activity {
  @Override public void onCreate(Bundle state) {
    super.onCreate(state);
    LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(Color.rgb(9,20,38));
    TextView title = new TextView(this); title.setText("UniShelf  •  MEGA"); title.setTextColor(Color.WHITE); title.setTextSize(20); title.setPadding(28,36,20,20); root.addView(title);
    WebView web = new WebView(this); WebSettings settings=web.getSettings(); settings.setJavaScriptEnabled(true); settings.setDomStorageEnabled(true); settings.setAllowFileAccess(false); settings.setAllowContentAccess(false); settings.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW); web.setWebViewClient(new WebViewClient()); web.loadUrl("https://mega.nz/fm"); root.addView(web,new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,0,1)); setContentView(root);
  }
  @Override public void onBackPressed(){ WebView w=(WebView)((ViewGroup)findViewById(android.R.id.content)).getChildAt(0); if(w instanceof ViewGroup && ((ViewGroup)w).getChildCount()>1){ } super.onBackPressed(); }
}
