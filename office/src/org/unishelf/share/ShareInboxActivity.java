package org.unishelf.share;
import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.provider.DocumentsContract;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.Spinner;
import android.widget.TextView;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;

/** Receives Android shares and places them in a private Received/Semester folder. */
public final class ShareInboxActivity extends Activity {
  private final ArrayList<Uri> incoming = new ArrayList<>();
  private Spinner destination;
  @Override public void onCreate(Bundle state) { super.onCreate(state); readIncoming(getIntent()); buildUi(); }
  private void readIncoming(Intent i) {
    if (Intent.ACTION_SEND.equals(i.getAction())) {
      Uri u = i.getParcelableExtra(Intent.EXTRA_STREAM);
      if (u != null) incoming.add(u); else if (i.getClipData() != null) incoming.add(i.getClipData().getItemAt(0).getUri());
    } else if (Intent.ACTION_SEND_MULTIPLE.equals(i.getAction())) {
      ArrayList<Uri> us = i.getParcelableArrayListExtra(Intent.EXTRA_STREAM);
      if (us != null) incoming.addAll(us);
    }
  }
  private void buildUi() {
    LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setPadding(32,32,32,32);
    TextView title = new TextView(this); title.setText("Share to UniShelf"); title.setTextSize(24); root.addView(title);
    TextView count = new TextView(this); count.setText(incoming.size()+" item(s) ready to receive"); root.addView(count);
    destination = new Spinner(this);
    String[] places = {"Received","Semester 1","Semester 2","Semester 3","Semester 4","Semester 5","Semester 6","Semester 7","Semester 8","Choose folder…"};
    destination.setAdapter(new ArrayAdapter<String>(this, android.R.layout.simple_spinner_dropdown_item, places)); root.addView(destination);
    Button save = new Button(this); save.setText("Save to UniShelf"); save.setOnClickListener(new View.OnClickListener(){ @Override public void onClick(View v){ saveIncoming(); }}); root.addView(save);
    setContentView(root);
  }
  private void saveIncoming() {
    if (incoming.isEmpty()) { finish(); return; }
    String place = (String) destination.getSelectedItem();
    if ("Choose folder…".equals(place)) { startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE),42); return; }
    for (Uri u : incoming) copyPrivate(u, place); finish();
  }
  @Override protected void onActivityResult(int requestCode,int resultCode,Intent data) {
    super.onActivityResult(requestCode,resultCode,data);
    if (requestCode==42 && resultCode==RESULT_OK && data!=null && data.getData()!=null) {
      Uri tree=data.getData(); try { getContentResolver().takePersistableUriPermission(tree,Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION); } catch(Exception ignored) {}
      for(Uri u:incoming) copyTree(u,tree); finish();
    }
  }
  private void copyPrivate(Uri u,String place) {
    File dir=new File(new File(getFilesDir(),"library"),safe(place)); if(!dir.exists()&&!dir.mkdirs()) return;
    String name=safe(displayName(u)); if(name.length()==0) name="shared-file";
    File tmp=new File(dir,System.currentTimeMillis()+"-"+name+".part"); File out=new File(dir,System.currentTimeMillis()+"-"+name);
    try(InputStream in=getContentResolver().openInputStream(u); FileOutputStream os=new FileOutputStream(tmp)) { if(in==null)return; byte[] b=new byte[32768]; int n; while((n=in.read(b))!=-1)os.write(b,0,n); os.getFD().sync(); if(!tmp.renameTo(out))tmp.delete(); } catch(Exception e){tmp.delete();}
  }
  private void copyTree(Uri u,Uri tree) {
    String name=safe(displayName(u)); if(name.length()==0)name="shared-file";
    try { Uri target=DocumentsContract.createDocument(getContentResolver(),tree,mime(u),name); if(target==null)return;
      try(InputStream in=getContentResolver().openInputStream(u); OutputStream out=getContentResolver().openOutputStream(target)) { if(in==null||out==null)return; byte[] b=new byte[32768]; int n; while((n=in.read(b))!=-1)out.write(b,0,n); }
    } catch(Exception ignored) {}
  }
  private String displayName(Uri u) { try(android.database.Cursor c=getContentResolver().query(u,new String[]{"_display_name"},null,null,null)){if(c!=null&&c.moveToFirst())return c.getString(0);}catch(Exception ignored){} String p=u.getLastPathSegment(); return p==null?"shared-file":p; }
  private String mime(Uri u) { String t=getContentResolver().getType(u); return t==null?"application/octet-stream":t; }
  private static String safe(String s) { if(s==null)return "shared-file"; return s.replaceAll("[^A-Za-z0-9._ -]","_").trim(); }
}
