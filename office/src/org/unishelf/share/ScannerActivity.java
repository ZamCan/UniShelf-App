package org.unishelf.share;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.Color;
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
import java.util.Collections;

/** Embedded camera capture surface. Captures pages into UniShelf's local scan inbox. */
public final class ScannerActivity extends Activity {
  private TextureView preview; private CameraDevice camera; private CameraCaptureSession session; private ImageReader reader;
  @Override public void onCreate(Bundle b) { super.onCreate(b); build(); }
  private void build() {
    FrameLayout root=new FrameLayout(this); root.setBackgroundColor(Color.rgb(9,20,38)); preview=new TextureView(this); root.addView(preview,new FrameLayout.LayoutParams(-1,-1));
    TextView title=new TextView(this); title.setText("UNISHELF  •  SCAN TO GO"); title.setTextColor(Color.WHITE); title.setTextSize(18); title.setPadding(32,48,16,16); root.addView(title);
    Button capture=new Button(this); capture.setText("CAPTURE PAGE"); capture.setTextColor(Color.WHITE); capture.setBackgroundColor(Color.rgb(27,110,130)); FrameLayout.LayoutParams cp=new FrameLayout.LayoutParams(-1,110); cp.gravity=android.view.Gravity.BOTTOM; cp.setMargins(32,16,32,36); root.addView(capture,cp); capture.setOnClickListener(v->take());
    setContentView(root); preview.setSurfaceTextureListener(new TextureView.SurfaceTextureListener(){ public void onSurfaceTextureAvailable(SurfaceTexture s,int w,int h){open();} public void onSurfaceTextureSizeChanged(SurfaceTexture s,int w,int h){} public boolean onSurfaceTextureDestroyed(SurfaceTexture s){return true;} public void onSurfaceTextureUpdated(SurfaceTexture s){} });
  }
  private void open() { if(android.os.Build.VERSION.SDK_INT>=23&&checkSelfPermission(Manifest.permission.CAMERA)!=PackageManager.PERMISSION_GRANTED){requestPermissions(new String[]{Manifest.permission.CAMERA},7);return;} try { CameraManager m=(CameraManager)getSystemService(Context.CAMERA_SERVICE); String id=m.getCameraIdList()[0]; reader=ImageReader.newInstance(preview.getWidth()>0?preview.getWidth():1280,preview.getHeight()>0?preview.getHeight():720,android.graphics.ImageFormat.JPEG,2); reader.setOnImageAvailableListener(r->{Image i=r.acquireLatestImage(); if(i!=null)save(i);},null); m.openCamera(id,new CameraDevice.StateCallback(){public void onOpened(CameraDevice c){camera=c;start();} public void onDisconnected(CameraDevice c){c.close();} public void onError(CameraDevice c,int e){c.close();}},null); } catch(Exception ignored){} }
  private void start(){ try { Surface s=new Surface(preview.getSurfaceTexture()); CaptureRequest.Builder b=camera.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW); b.addTarget(s); camera.createCaptureSession(java.util.Arrays.asList(s,reader.getSurface()),new CameraCaptureSession.StateCallback(){public void onConfigured(CameraCaptureSession x){session=x;try{x.setRepeatingRequest(b.build(),null,null);}catch(Exception ignored){}} public void onConfigureFailed(CameraCaptureSession x){}},null);}catch(Exception ignored){} }
  private void take(){try{CaptureRequest.Builder b=camera.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE);b.addTarget(reader.getSurface());session.capture(b.build(),null,null);}catch(Exception ignored){}}
  private void save(Image image){try{File d=new File(getFilesDir(),"scans/Received");d.mkdirs();File f=new File(d,System.currentTimeMillis()+".jpg");ByteBuffer b=image.getPlanes()[0].getBuffer();byte[] x=new byte[b.remaining()];b.get(x);try(FileOutputStream o=new FileOutputStream(f)){o.write(x);o.getFD().sync();} }catch(Exception ignored){}finally{image.close();}}
  @Override protected void onDestroy(){if(session!=null)session.close();if(camera!=null)camera.close();if(reader!=null)reader.close();super.onDestroy();}
}
