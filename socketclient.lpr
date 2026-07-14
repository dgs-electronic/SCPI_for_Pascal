program socketclient;

{$mode objfpc}{$H+}

uses
  Sockets, SysUtils, SCPIviaEthernet, SiglentSPD3303X, Crt;

var
  SPD3303 : TSiglentSPD3303X;

begin
  SPD3303 := TSiglentSPD3303X.Create;
  SPD3303.SetIP_Adress('192.168.178.67');
  //SPD3303.SetIP_Adress('192.168.178.212');
  //SPD3303.SetIP_Port(5025);
  //SPD3303.SetEOLString(''{#13#10});
  SPD3303.Connect;
  sleep(300);
  SPD3303.SendIDN;
  sleep(300);
  writeln(SPD3303.getInstrumentID);
  if SPD3303.ConnectedInstrumentIsCompatible then
  begin
    writeln('Das angeschlossene Instrument ist zu dieser Klasse kompatibel!');
  end else
  begin
    writeln('ERROR: Das Instrument scheint nicht kompatibel zu sein!');
  end;
  SPD3303.enableOutput(1);
  sleep(300);
  SPD3303.enableOutput(2);
  sleep(300);
  SPD3303.enableOutput(3);
  sleep(300);
  SPD3303.disableOutput(1);
  sleep(300);
  SPD3303.disableOutput(2);
  sleep(300);
  SPD3303.disableOutput(3);
  sleep(300);
  SPD3303.setMode(INDEPENDANT);
  sleep(300);
  SPD3303.setMode(SERIELL);
  sleep(300);
  SPD3303.setMode(PARALLEL);
  sleep(300);
  SPD3303.setMode(INDEPENDANT);




  SPD3303.Disconnect;
  SPD3303.Free;
  Readln;
end.

{
var
  SockHandle : LongInt;
  ServerAddr : TInetSockAddr;
  TargetIP   : String = '192.168.178.67'; // Target server IP (Netzteil)
  TargetPort : Word = 5025;          // Target server port SCPI
  MessageStr : String = '*IDN?' + #10;
  Buffer     : array[0..1024] of Char;
  BytesRead  : LongInt;

begin
  // 1. Create a socket (AF_INET = IPv4, SOCK_STREAM = TCP)
  SockHandle := fpSocket(AF_INET, SOCK_STREAM, 0);
  if SockHandle = -1 then
  begin
    Writeln('Failed to create socket. Error: ', SysErrorMessage(SocketError));
    Exit;
  end;

  // 2. Define the remote server coordinates
  ServerAddr.sin_family := AF_INET;
  ServerAddr.sin_port   := htons(TargetPort);         // Convert port byte-order
  ServerAddr.sin_addr   := StrToNetAddr(TargetIP);    // Convert IP string to network address

  Writeln('Connecting to ', TargetIP, ' on port ', TargetPort, '...');

  // 3. Initiate the connection
  if fpConnect(SockHandle, @ServerAddr, sizeof(ServerAddr)) < 0 then
  begin
    Writeln('Connection failed. Error: ', SysErrorMessage(SocketError));
    CloseSocket(SockHandle);
    //fpClose(SockHandle);
    Exit;
  end;

  Writeln('Connected successfully!');

  // 4. Send some data to the server
  fpSend(SockHandle, @MessageStr[1], Length(MessageStr), 0);

  // 5. Receive a response back
  FillChar(Buffer, SizeOf(Buffer), 0);
  BytesRead := fpRecv(SockHandle, @Buffer, SizeOf(Buffer) - 1, 0);
  if BytesRead > 0 then
  begin
    Writeln('Server replied: ', Buffer);
  end;

  // 6. Tear down connection and free descriptor
  fpShutdown(SockHandle, 2);
  CloseSocket(SockHandle);
  //fpClose(SockHandle);
  Writeln('Connection closed.');
end.
}

