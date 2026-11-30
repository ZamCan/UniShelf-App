package org.unishelf.notes;

import android.app.*;
import android.os.*;
import android.content.*;
import android.net.Uri;
import android.text.*;
import android.view.*;
import android.view.inputmethod.EditorInfo;
import android.widget.*;
import java.io.*;
import java.util.*;
import org.json.*;

public final class NotesActivity extends Activity {
    private LinearLayout root, list; private EditText search, title, body, folder; private String currentId;
    private final Handler handler=new Handler(Looper.getMainLooper()); private Runnable pendingSave;
    private File dir(){ File d=new File(getFilesDir(),"notes"); if(!d.isDirectory()) d.mkdirs(); return d; }
    @Override public void onCreate(Bundle b){ super.onCreate(b); setTitle("UniShelf Notes"); buildList(); }
    private void buildList(){
        root=new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setPadding(24,18,24,12);
        LinearLayout bar=new LinearLayout(this); search=new EditText(this); search.setHint("Search notes"); search.setSingleLine();
        bar.addView(search,new LinearLayout.LayoutParams(0,60,1)); Button add=button("+ Note"); add.setOnClickListener(v->openEditor(null)); bar.addView(add,new LinearLayout.LayoutParams(120,60)); root.addView(bar);
        list=new LinearLayout(this); list.setOrientation(LinearLayout.VERTICAL); ScrollView scroll=new ScrollView(this); scroll.addView(list); root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
        Button notion=button("Optional Notion connection"); notion.setOnClickListener(v->startActivity(new Intent(this,NotionActivity.class))); root.addView(notion);
        search.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int a,int c,int d){}public void onTextChanged(CharSequence s,int a,int b,int c){refresh(s.toString());}public void afterTextChanged(Editable e){}}); setContentView(root); refresh("");
    }
    private Button button(String text){ Button b=new Button(this); b.setText(text); return b; }
    private List<JSONObject> readAll(){ List<JSONObject> out=new ArrayList<>(); File[] fs=dir().listFiles((d,n)->n.endsWith(".json")); if(fs==null)return out; for(File f:fs)try{out.add(new JSONObject(read(f)));}catch(Exception ignored){} Collections.sort(out,(a,b)->Long.compare(b.optLong("updated"),a.optLong("updated"))); return out; }
    private String read(File f)throws IOException{StringBuilder s=new StringBuilder();try(BufferedReader r=new BufferedReader(new FileReader(f))){String x;while((x=r.readLine())!=null)s.append(x);}return s.toString();}
    private void write(File f,String s)throws IOException{File t=new File(f.getPath()+".tmp");try(FileOutputStream o=new FileOutputStream(t)){o.write(s.getBytes("UTF-8"));o.getFD().sync();}if(!t.renameTo(f)){try(FileOutputStream o=new FileOutputStream(f)){o.write(s.getBytes("UTF-8"));o.getFD().sync();}t.delete();}}
    private void refresh(String q){if(list==null)return; list.removeAllViews(); q=q.toLowerCase(Locale.US); for(JSONObject n:readAll()){String text=n.optString("title")+" "+n.optString("body");if(!text.toLowerCase(Locale.US).contains(q))continue; Button b=button(n.optString("title","Untitled")+"  ·  "+n.optString("folder","General"));b.setGravity(Gravity.START);b.setOnClickListener(v->openEditor(n.optString("id")));list.addView(b);}}
    private void openEditor(String id){currentId=id; LinearLayout e=new LinearLayout(this);e.setOrientation(LinearLayout.VERTICAL);e.setPadding(24,18,24,12); title=new EditText(this);title.setHint("Note title");title.setSingleLine();e.addView(title); folder=new EditText(this);folder.setHint("Folder (General)");folder.setSingleLine();e.addView(folder); body=new EditText(this);body.setHint("Write an academic note…");body.setGravity(Gravity.TOP);body.setMinLines(14);body.setInputType(0x00004001|0x00000080);body.setImeOptions(EditorInfo.IME_FLAG_NO_EXTRACT_UI);e.addView(body,new LinearLayout.LayoutParams(-1,0,1)); LinearLayout actions=new LinearLayout(this);Button checklist=button("☑");checklist.setOnClickListener(v->body.append("\n☐ "));Button attach=button("Attach");attach.setOnClickListener(v->pickAttachment());Button save=button("Save");save.setOnClickListener(v->{saveNow();finish();});actions.addView(checklist);actions.addView(attach);actions.addView(save);e.addView(actions); if(id!=null)load(id); TextWatcher w=new TextWatcher(){public void beforeTextChanged(CharSequence s,int a,int c,int d){}public void onTextChanged(CharSequence s,int a,int b,int c){scheduleSave();}public void afterTextChanged(Editable x){}};title.addTextChangedListener(w);folder.addTextChangedListener(w);body.addTextChangedListener(w);setContentView(e); }
    private void load(String id){try{JSONObject n=new JSONObject(read(new File(dir(),id+".json")));title.setText(n.optString("title"));folder.setText(n.optString("folder"));body.setText(n.optString("body"));}catch(Exception ignored){}}
    private void scheduleSave(){if(currentId==null)currentId=UUID.randomUUID().toString();if(pendingSave!=null)handler.removeCallbacks(pendingSave);pendingSave=()->saveNow();handler.postDelayed(pendingSave,1200);}
    private void saveNow(){if(title==null)return;try{JSONObject n=new JSONObject();n.put("id",currentId==null?UUID.randomUUID().toString():currentId);n.put("title",title.getText().toString().trim().isEmpty()?"Untitled":title.getText().toString());n.put("folder",folder.getText().toString().trim().isEmpty()?"General":folder.getText().toString());n.put("body",body.getText().toString());n.put("updated",System.currentTimeMillis());write(new File(dir(),n.getString("id")+".json"),n.toString());}catch(Exception ignored){}}
    private void pickAttachment(){Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("*/*");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,4);}
    @Override protected void onActivityResult(int r,int c,Intent d){super.onActivityResult(r,c,d);if(r==4&&c==RESULT_OK&&d!=null&&d.getData()!=null){try{Uri u=d.getData();getContentResolver().takePersistableUriPermission(u,Intent.FLAG_GRANT_READ_URI_PERMISSION);body.append("\n[Attachment: "+u.toString()+"]\n");scheduleSave();}catch(Exception ignored){}}}
    @Override public void onBackPressed(){saveNow();super.onBackPressed();}
}
