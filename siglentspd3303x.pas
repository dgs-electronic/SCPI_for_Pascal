unit SiglentSPD3303X;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, SCPIviaEthernet;

type
  TMode = (INDEPENDANT=0,SERIELL,PARALLEL);

  TSiglentSPD3303X = class(TSCPIviaEthernet)
    public
      constructor Create;
      destructor Destroy; override;
      function ConnectedInstrumentIsCompatible : Boolean;
      function measureCurrent(channel : integer) : real;
      function measureVoltage(channel : integer) : real;
      function measurePower(channel : integer) : real;
      procedure saveInstState(memslot : integer);
      procedure recallInstState(memslot : integer);
      procedure setCurrent(channel : integer; current: real);
      procedure setVoltage(channel : integer; voltage: real);
      procedure enableOutput(channel : integer);
      procedure disableOutput(channel : integer);
      procedure setMode(mode : TMode);
    private

  end;

implementation

constructor TSiglentSPD3303X.Create;
begin
  inherited;
  SetEOLString('');  //The SPD3303X does not use any line ending sequence like #10#13
end;

destructor TSiglentSPD3303X.Destroy;
begin
  inherited;
end;

function TSiglentSPD3303X.ConnectedInstrumentIsCompatible : Boolean;
var
  instID : string;
begin
  instID:=getInstrumentID;
  if instID.Contains('Siglent') and instID.Contains('SPD3303') then
  begin
   result := true;
  end
  else
  begin
   result := false;
  end;
end;

procedure TSiglentSPD3303X.saveInstState(memslot : integer);
begin
  if (memslot <= 5) and (memslot > 0) then
  begin
   Send('*SAV '+IntToStr(memslot));
  end;
end;

procedure TSiglentSPD3303X.recallInstState(memslot : integer);
begin
  if (memslot <= 5) and (memslot > 0) then
  begin
   Send('*RCL '+IntToStr(memslot));
  end;
end;

function TSiglentSPD3303X.measureCurrent(channel : integer) : real;
var
  answer : string;
begin
  answer := '0.0';
  if (channel <= 2) and (channel > 0) then
  begin
    send('MEAS CURR? CH'+IntToStr(channel));
    if Receive > 0 then
    begin
      answer := getReceiveBuffer;
    end;
  end;
  Result:=StrToFloat(answer);
end;

function TSiglentSPD3303X.measureVoltage(channel : integer) : real;
var
  answer : string;
begin
  answer := '0.0';
  if (channel <= 2) and (channel > 0) then
  begin
    send('MEAS VOLT? CH'+IntToStr(channel));
    if Receive > 0 then
    begin
      answer := getReceiveBuffer;
    end;
  end;
  Result:=StrToFloat(answer);
end;

function TSiglentSPD3303X.measurePower(channel : integer) : real;
var
  answer : string;
begin
  answer := '0.0';
  if (channel <= 2) and (channel > 0) then
  begin
    send('MEAS POWE? CH'+IntToStr(channel));
    if Receive > 0 then
    begin
      answer := getReceiveBuffer;
    end;
  end;
  Result:=StrToFloat(answer);
end;

procedure TSiglentSPD3303X.setCurrent(channel : integer; current: real);
var
  value : string;
begin
  value := String(current);
  if (channel <= 2) and (channel > 0) then
  begin
    send('CH'+IntToStr(channel)+':CURR '+value);
  end;
end;

procedure TSiglentSPD3303X.setVoltage(channel : integer; voltage: real);
var
  value : string;
begin
  value := String(voltage);
  if (channel <= 2) and (channel > 0) then
  begin
    send('CH'+IntToStr(channel)+':VOLT '+value);
  end;
end;

procedure TSiglentSPD3303X.enableOutput(channel : integer);
begin
  if (channel <= 3) and (channel > 0) then
  begin
    send('OUTP CH'+IntToStr(channel)+',ON');
  end;
end;

procedure TSiglentSPD3303X.disableOutput(channel : integer);
begin
  if (channel <= 3) and (channel > 0) then
  begin
    send('OUTP CH'+IntToStr(channel)+',OFF');
  end;
end;

procedure TSiglentSPD3303X.setMode(mode : TMode);
var
  Value : string;
begin
  case mode of
  INDEPENDANT: Value:='0';
  SERIELL: Value:='1';
  PARALLEL: Value:='2';
  end;

  send('OUTP:TRACK '+Value);
end;

end.

