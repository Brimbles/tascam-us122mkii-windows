# Plays about 9 seconds of beeps through the default Windows output in shared mode, as a browser would.
# -Beeps sets how many beeps play in each 3-second group (up to 8). Changes no settings.
# OK means Windows accepted the sound. Only your ears can tell you it reached the headphones.
param([int]$Beeps = 8)
Add-Type -TypeDefinition @'
using System; using System.Threading; using System.Runtime.InteropServices;
[ComImport,Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDE2 {}
[ComImport,Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IEnum2 { [PreserveSig] int EnumAudioEndpoints(int f,int m,out IntPtr c); [PreserveSig] int GetDefaultAudioEndpoint(int f,int r,out IDev2 d); }
[ComImport,Guid("D666063F-1587-4E43-81F1-B948E807363F"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDev2 { [PreserveSig] int Activate(ref Guid i,int c,IntPtr p,[MarshalAs(UnmanagedType.IUnknown)] out object o); }
[ComImport,Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface ICli {
 [PreserveSig] int Initialize(int mode,int flags,long dur,long per,IntPtr fmt,IntPtr sess);
 [PreserveSig] int GetBufferSize(out uint n); [PreserveSig] int GetStreamLatency(out long l); [PreserveSig] int GetCurrentPadding(out uint p);
 [PreserveSig] int IsFormatSupported(int m,IntPtr f,out IntPtr c); [PreserveSig] int GetMixFormat(out IntPtr f); [PreserveSig] int GetDevicePeriod(out long a,out long b);
 [PreserveSig] int Start(); [PreserveSig] int Stop(); [PreserveSig] int Reset(); [PreserveSig] int SetEventHandle(IntPtr h);
 [PreserveSig] int GetService(ref Guid i,[MarshalAs(UnmanagedType.IUnknown)] out object o); }
[ComImport,Guid("F294ACFC-3146-4483-A7BF-ADDCA7C260E2"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IRen { [PreserveSig] int GetBuffer(uint n,out IntPtr p); [PreserveSig] int ReleaseBuffer(uint n,int f); }
[ComImport,Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IMet2 { [PreserveSig] int GetPeak(out float p); }
public static class Probe {
 static string H(int h){ return "0x"+h.ToString("X8"); }
 public static string Run(int beeps){
  IDev2 d; int h=((IEnum2)new MMDE2()).GetDefaultAudioEndpoint(0,1,out d); if(h!=0) return "GetDefault "+H(h);
  Guid g=typeof(ICli).GUID; object o; h=d.Activate(ref g,23,IntPtr.Zero,out o); if(h!=0) return "Activate "+H(h);
  var c=(ICli)o; object mo; Guid mg=typeof(IMet2).GUID; d.Activate(ref mg,23,IntPtr.Zero,out mo); float pk,maxPk=0; long fr=0; IntPtr f; h=c.GetMixFormat(out f); if(h!=0) return "MixFormat "+H(h);
  int ch=Marshal.ReadInt16(f,2), rate=Marshal.ReadInt32(f,4), bits=Marshal.ReadInt16(f,14);
  h=c.Initialize(0,0,5000000,0,f,IntPtr.Zero); if(h!=0) return "FAILED Initialize "+H(h)+" (mix "+rate+" Hz)";
  uint n; c.GetBufferSize(out n); g=typeof(IRen).GUID; h=c.GetService(ref g,out o); if(h!=0) return "GetService "+H(h); var r=(IRen)o;
  long sent=0; double ph=0; h=c.Start(); if(h!=0) return "FAILED Start "+H(h);
  var end=DateTime.UtcNow.AddSeconds(9); uint pad=0;
  while(DateTime.UtcNow<end){ h=c.GetCurrentPadding(out pad); if(h!=0) return "FAILED mid-stream "+H(h)+" after "+sent+" frames";
   uint free=n-pad; if(free>0){ IntPtr p; h=r.GetBuffer(free,out p); if(h!=0) return "FAILED GetBuffer "+H(h);
    if(bits==32){ var a=new float[free*ch]; for(int i=0;i<free;i++){ double t=(fr++/(double)rate)%3.0; bool on=t<beeps*0.35&&(t%0.35)<0.2; float v=on?(float)(0.12*Math.Sin(ph)):0f; ph+=2*Math.PI*660/rate; for(int k=0;k<ch;k++) a[i*ch+k]=v; } Marshal.Copy(a,0,p,a.Length); r.ReleaseBuffer(free,0);} else r.ReleaseBuffer(free,2);
    sent+=free; } ((IMet2)mo).GetPeak(out pk); if(pk>maxPk) maxPk=pk; Thread.Sleep(20); }
  c.GetCurrentPadding(out pad); c.Stop(); double played=(sent-pad)/(double)rate;
  return (played>8.5?"OK":"STALLED")+" mix="+rate+" Hz, "+ch+" ch, played "+played.ToString("F2")+" s of 9 s, Windows meter peak on default device="+maxPk.ToString("F3"); } }
'@
[Probe]::Run($Beeps)
