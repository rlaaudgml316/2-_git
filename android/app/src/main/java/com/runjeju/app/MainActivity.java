package com.runjeju.app;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

/**
 * RUN JEJU: 배포된 인터넷 주소를 앱 화면으로 보여 주는 WebView 앱입니다.
 * 서버와 DB(Supabase)는 웹 서비스와 같은 것을 그대로 씁니다. 앱 안에는 비밀키가 없습니다.
 */
public class MainActivity extends Activity {

    private static final String START_URL = "https://run-jeju.vercel.app/";
    private static final String APP_HOST = "run-jeju.vercel.app";
    private static final int FILE_REQ = 1001;

    private WebView web;
    private ValueCallback<Uri[]> fileCallback;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        web = new WebView(this);
        setContentView(web);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);          // 로그인 상태(localStorage) 유지에 필요
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(true);
        s.setMediaPlaybackRequiresUserGesture(true);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);

        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest req) {
                Uri u = req.getUrl();
                if ("https".equals(u.getScheme()) && APP_HOST.equals(u.getHost())) {
                    return false;               // 우리 서비스 안의 이동은 앱 안에서
                }
                try {                           // 그 밖의 주소는 브라우저로
                    startActivity(new Intent(Intent.ACTION_VIEW, u));
                } catch (Exception ignored) { }
                return true;
            }

            @Override
            public void onReceivedError(WebView view, WebResourceRequest req, WebResourceError err) {
                if (req.isForMainFrame()) {
                    String html = "<meta name='viewport' content='width=device-width,initial-scale=1'>"
                        + "<body style='font-family:sans-serif;text-align:center;padding:64px 24px;background:#F1F7F5;color:#17332f'>"
                        + "<h2>인터넷에 연결되지 않았어요</h2>"
                        + "<p>연결을 확인한 뒤 다시 시도해 주세요.</p>"
                        + "<p><button style='font-size:18px;padding:12px 28px;border:0;border-radius:12px;background:#0F8F83;color:#fff' "
                        + "onclick=\"location.href='" + START_URL + "'\">다시 시도</button></p></body>";
                    view.loadDataWithBaseURL(START_URL, html, "text/html", "UTF-8", null);
                }
            }

            @Override
            public void onPageStarted(WebView view, String url, Bitmap favicon) {
                super.onPageStarted(view, url, favicon);
            }
        });

        // 사진 올리기('사진과 함께 남길래요') 같은 파일 선택 창 지원
        web.setWebChromeClient(new WebChromeClient() {
            @Override
            public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> cb, FileChooserParams params) {
                if (fileCallback != null) fileCallback.onReceiveValue(null);
                fileCallback = cb;
                try {
                    startActivityForResult(params.createIntent(), FILE_REQ);
                } catch (Exception e) {
                    fileCallback = null;
                    return false;
                }
                return true;
            }
        });

        if (savedInstanceState != null) {
            web.restoreState(savedInstanceState);
        } else {
            web.loadUrl(START_URL);
        }
    }

    @Override
    protected void onActivityResult(int req, int res, Intent data) {
        if (req == FILE_REQ && fileCallback != null) {
            fileCallback.onReceiveValue(WebChromeClient.FileChooserParams.parseResult(res, data));
            fileCallback = null;
            return;
        }
        super.onActivityResult(req, res, data);
    }

    @Override
    protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        web.saveState(out);
    }

    @Override
    public void onBackPressed() {
        // 웹 앱은 자체 화면 이동(STACK)을 쓰므로, 먼저 웹 앱의 '뒤로'를 시도하고 안 되면 앱을 닫습니다.
        web.evaluateJavascript(
            "(function(){try{if(typeof STACK!=='undefined'&&STACK.length){goBack();return 1}}catch(e){}return 0})()",
            value -> {
                if ("1".equals(value)) return;
                if (web.canGoBack()) web.goBack();
                else MainActivity.super.onBackPressed();
            });
    }
}
