package org.unishelf.share;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.SurfaceTexture;
import android.hardware.camera2.CameraCaptureSession;
import android.hardware.camera2.CameraDevice;
import android.hardware.camera2.CameraManager;
import android.hardware.camera2.CaptureRequest;
import android.media.Image;
import android.media.ImageReader;
import android.os.Bundle;
import android.os.Environment;
import android.view.Surface;
import android.view.TextureView;
import android.view.View;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.TextView;
import java.io.File;
import java.io.FileOutputStream;
import java.nio.ByteBuffer;


/** Embedded camera capture surface. Captures pages into UniShelf's local scan inbox. */
public final class ScannerActivity extends Activity {
  private TextureView preview; private CameraDevice camera; private CameraCaptureSession session; private ImageReader reader; private TextView status; private int pageCount;
  @Override public void onCreate(Bundle b) { super.onCreate(b); build(); }
  private void build() {
    FrameLayout root=new FrameLayout(this); root.setBackgroundColor(Color.rgb(9,20,38)); preview=new TextureView(this); root.addView(preview,new FrameLayout.LayoutParams(-1,-1));
    TextView title=new TextView(this); title.setText("UNISHELF  •  SCAN TO GO"); title.setTextColor(Color.WHITE); title.setTextSize(18); title.setPadding(32,48,16,16); root.addView(title); status=new TextView(this); status.setText("Align the page inside the frame  •  0 pages"); status.setTextColor(Color.WHITE); status.setPadding(32,16,16,16); root.addView(status);
    Button capture=new Button(this); capture.setText("CAPTURE PAGE"); capture.setTextColor(Color.WHITE); capture.setBackgroundColor(Color.rgb(27,110,130)); FrameLayout.LayoutParams cp=new FrameLayout.LayoutParams(-1,110); cp.gravity=android.view.Gravity.BOTTOM; cp.setMargins(32,16,32,36); root.addView(capture,cp); capture.setOnClickListener(v->take());
    setContentView(root); preview.setSurfaceTextureListener(new TextureView.SurfaceTextureListener(){ public void onSurfaceTextureAvailable(SurfaceTexture s,int w,int h){open();} public void onSurfaceTextureSizeChanged(SurfaceTexture s,int w,int h){} public boolean onSurfaceTextureDestroyed(SurfaceTexture s){return true;} public void onSurfaceTextureUpdated(SurfaceTexture s){} });
  }
  private void open() { if(android.os.Build.VERSION.SDK_INT>=23&&checkSelfPermission(Manifest.permission.CAMERA)!=PackageManager.PERMISSION_GRANTED){requestPermissions(new String[]{Manifest.permission.CAMERA},7);return;} try { CameraManager m=(CameraManager)getSystemService(Context.CAMERA_SERVICE); String id=m.getCameraIdList()[0]; reader=ImageReader.newInstance(preview.getWidth()>0?preview.getWidth():1280,preview.getHeight()>0?preview.getHeight():720,android.graphics.ImageFormat.JPEG,2); reader.setOnImageAvailableListener(r->{Image i=r.acquireLatestImage(); if(i!=null)save(i);},null); m.openCamera(id,new CameraDevice.StateCallback(){public void onOpened(CameraDevice c){camera=c;start();} public void onDisconnected(CameraDevice c){c.close();} public void onError(CameraDevice c,int e){c.close();}},null); } catch(Exception ignored){} }
  private void start(){ try { Surface s=new Surface(preview.getSurfaceTexture()); CaptureRequest.Builder b=camera.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW); b.addTarget(s); camera.createCaptureSession(java.util.Arrays.asList(s,reader.getSurface()),new CameraCaptureSession.StateCallback(){public void onConfigured(CameraCaptureSession x){session=x;try{x.setRepeatingRequest(b.build(),null,null);}catch(Exception ignored){}} public void onConfigureFailed(CameraCaptureSession x){}},null);}catch(Exception ignored){} }
  private void take(){try{CaptureRequest.Builder b=camera.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE);b.addTarget(reader.getSurface());session.capture(b.build(),null,null);}catch(Exception ignored){}}
  private void save(Image image){try{File d=new File(getFilesDir(),"scans/Received");d.mkdirs();ByteBuffer b=image.getPlanes()[0].getBuffer();byte[] x=new byte[b.remaining()];b.get(x);long stamp=System.currentTimeMillis();File f=new File(d,stamp+".jpg");try(FileOutputStream o=new FileOutputStream(f)){o.write(x);o.getFD().sync();} Bitmap source=BitmapFactory.decodeByteArray(x,0,x.length);if(source!=null){Bitmap enhanced=enhance(source);File e=new File(d,stamp+"-enhanced.jpg");try(FileOutputStream o=new FileOutputStream(e)){enhanced.compress(Bitmap.CompressFormat.JPEG,92,o);o.getFD().sync();}enhanced.recycle();source.recycle();}pageCount++;runOnUiThread(()->{if(status!=null)status.setText("Page captured  •  "+pageCount+" page(s)  •  ready for Share to UniShelf");});}catch(Exception ignored){}finally{image.close();}}
  private static Bitmap enhance(Bitmap input){Bitmap out=input.copy(Bitmap.Config.ARGB_8888,true);int w=out.getWidth(),h=out.getHeight();int[] px=new int[w*h];out.getPixels(px,0,w,0,0,w,h);for(int i=0;i<px.length;i++){int c=px[i];int y=(299*Color.red(c)+587*Color.green(c)+114*Color.blue(c))/1000;int v=Math.max(0,Math.min(255,(y-128)*3/2+128));px[i]=Color.rgb(v,v,v);}out.setPixels(px,0,w,0,0,w,h);return out;}
  @Override protected void onDestroy(){if(session!=null)session.close();if(camera!=null)camera.close();if(reader!=null)reader.close();super.onDestroy();}
}
