unit SCPIviaEthernet;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, Sockets, SysUtils;

const
  BufferSize = 1024;

type TSCPIviaEthernet = class
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetIP_Adress(ip: string);
    procedure SetIP_Port(port: word);
    procedure SetEOLString(str : string);
    procedure Connect;
    procedure Disconnect;
    procedure Send(Message: string);
    procedure SendIDN;
    function Receive : LongInt;
    function Receive(var Buf : array of char):LongInt; //overload;
    function getInstrumentID : string;
    function getReceiveBuffer : string;

  private
    SockHandle   : LongInt;
    ServerAddr   : TInetSockAddr;
    TargetIP     : String; // Target server IP (Netzteil)
    TargetPort   : Word;       // Target server port SCPI
    MessageStr   : String;
    EndofLine    : String;
    Buffer       : array[0..BufferSize] of Char;
    BytesRead    : LongInt;
    InstrumentId : String;


end;

implementation

destructor TSCPIviaEthernet.Destroy;
begin
  CloseSocket(SockHandle);
  inherited;
end;

constructor TSCPIviaEthernet.Create;
begin
  TargetIP   := '192.168.178.67'; // Target server IP (Netzteil)
  TargetPort := 5025;          // Target server port SCPI
  MessageStr := '*IDN?';
  FillChar(Buffer, SizeOf(Buffer), 0);
  EndofLine  := #10; //#10=Linefeed #13=Carriage Return
  BytesRead  := 0;
  InstrumentId:='?';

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
  inherited;
end;

procedure TSCPIviaEthernet.SetIP_Adress(ip: string);
begin
  TargetIP:=ip;
end;

procedure TSCPIviaEthernet.SetIP_Port(port: word);
begin
  TargetPort:=port;
end;

procedure TSCPIviaEthernet.Connect;
begin
  ServerAddr.sin_family := AF_INET;
  ServerAddr.sin_port   := htons(TargetPort);         // Convert port byte-order
  ServerAddr.sin_addr   := StrToNetAddr(TargetIP);    // Convert IP string to network address
  // 3. Initiate the connection
  if fpConnect(SockHandle, @ServerAddr, sizeof(ServerAddr)) < 0 then
  begin
    Writeln('Connection failed. Error: ', SysErrorMessage(SocketError));
    CloseSocket(SockHandle);
    //fpClose(SockHandle);
    Exit;
  end;
end;

procedure TSCPIviaEthernet.Send(Message: string);
begin
  MessageStr:=Message + EndofLine;
  // 4. Send some data to the server
  fpSend(SockHandle, @MessageStr[1], Length(MessageStr), 0);
end;

function TSCPIviaEthernet.Receive : LongInt;
begin
  // 5. Receive a response back
  FillChar(Buffer, SizeOf(Buffer), 0);
  BytesRead := fpRecv(SockHandle, @Buffer, SizeOf(Buffer) - 1, 0);
  Result:=BytesRead;
end;

procedure TSCPIviaEthernet.SetEOLString(str: string);
begin
  EndofLine:=str;
end;

procedure TSCPIviaEthernet.SendIDN;
begin
  Send('*IDN?');
  if Receive > 0 then
  begin
    InstrumentId:=String(Buffer);
  end;
end;

function TSCPIviaEthernet.getInstrumentID: string;
begin
  if InstrumentId = '?' then
  begin
    SendIDN;
  end;
  Result:=InstrumentId;
end;

procedure TSCPIviaEthernet.Disconnect;
begin
  fpShutdown(SockHandle, 2);
end;

function TSCPIviaEthernet.Receive(var Buf : array of char):LongInt;
begin
  FillChar(Buf, SizeOf(Buf), 0);
  BytesRead := fpRecv(SockHandle, @Buf, SizeOf(Buf) - 1, 0);
  Result:=BytesRead;
end;

function TSCPIviaEthernet.getReceiveBuffer : string;
begin
  Result := String(Buffer);
end;

end.

