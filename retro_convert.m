clear; clc;
% --- 設定パラメータ ---
inputFileName='DrawCard.mp3'; %読み込むファイル名
outputFileName='retro_8bit_style_draw_card.wav';
targetFs=8000; % 目標サンプリング周波数（低いほどこもった音になる。8000~11025推奨）
nBits=4; % 目標ビット深度（実は8bitだっと綺麗すぎるため、4~6bitがそれっぽい）

% --- 1. 音声の読み込み ---
[y, Fs]=audioread(inputFileName);

% ステレオの場合はモノラルに変換（レトロ感が増します）
if size(y, 2)>1
    y=mean(y,2);
end

% --- 2. ダウンサンプリング（周波数帯域を制限、interp1を使用）---
% 元の時間の長さ
duration=(length(y)-1)/Fs;

% 元の時間軸ベクトル
t_old=linspace(0, duration, length(y));

% 新しい（粗い）時間軸ベクトルを作成
% 0秒から終了まで、1/targetFs秒刻みで作成
t_new=0:(1/targetFs):duration;

% 線形補間で新しい時間軸上の値を取得
% 'linear'は滑らか、'nearestにするとより荒々しい音になる
y_down=interp1(t_old, y ,t_new, "linear");

% 行ベクトル、列ベクトルの整合性を保つため、転置が必要な場合の処理
if size(y_down, 1)==1
    y_down=y_down';
end


% --- 3. 量子化ビット数の削減（Bit Crushing）---
% 波形の振幅を階段状にする処理
steps=2^nBits;
y_crushed=round(y_down*(steps/2))/(steps/2);

% --- 4. 矩形波変換（よりファミコン風にする場合）---
% より破壊的なサウンドになる
y_crushed=0.5*sign(y_crushed);

% --- 5. 保存と再生 ---
% 書き出し
audiowrite(outputFileName, y_crushed, targetFs);

% プロットして波形の違いを確認
t=(0:length(y_crushed)-1)/targetFs;
figure;
plot(t(1:200), y_crushed(1:200),'LineWidth', 1.5);
title(['Simulated' num2str(nBits) '-bit/' num2str(targetFs) 'Hz Audio']);
xlabel('Time(s)');
ylabel('Amplitude');
grid on;

disp('変換完了。再生して確認。')
sound(y_crushed, targetFs);