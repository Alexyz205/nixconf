# GTA 6 gradients sampled from the promo art by Grabient.
#
# `logo` is the primary brand gradient (orange -> pink -> purple -> blue) and
# `sunset` is the secondary source for shades the logo gradient does not cover
# (violet/pink highlights). `vice.nix` exposes both and derives its readable
# accent roles from them.
{
  logo = {
    title = "GTA 6 logo gradient";
    name = "Vivid orange, pink, purple and blue";
    url = "https://grabient.com/kIf-TR3_cmofFDohxznDFsQ8ITNdzg?steps=32&angle=0";
    angle = 0;
    anchors = [
      {
        l = 0.765;
        c = 0.157;
        h = 52.9;
        hex = "#ff9347";
      }
      {
        l = 0.721;
        c = 0.174;
        h = 25.6;
        hex = "#ff726a";
      }
      {
        l = 0.662;
        c = 0.225;
        h = -8.4;
        hex = "#f143a2";
      }
      {
        l = 0.605;
        c = 0.231;
        h = -30.8;
        hex = "#c739c3";
      }
      {
        l = 0.501;
        c = 0.188;
        h = -66.8;
        hex = "#6c43c2";
      }
      {
        l = 0.516;
        c = 0.181;
        h = -94.9;
        hex = "#335dce";
      }
    ];
    colors = [
      "#ff9347"
      "#ff904b"
      "#ff8c50"
      "#ff8756"
      "#ff815c"
      "#ff7a63"
      "#ff7369"
      "#ff6c70"
      "#fe6477"
      "#fd5c81"
      "#fb538a"
      "#f84b95"
      "#f3459e"
      "#ee41a7"
      "#e83dad"
      "#e33bb3"
      "#dd39b8"
      "#d639bc"
      "#cd39c0"
      "#c239c5"
      "#b43bc7"
      "#a43cc8"
      "#933ec7"
      "#843fc5"
      "#7541c3"
      "#6a44c2"
      "#6047c3"
      "#574cc6"
      "#4d51c8"
      "#4456cb"
      "#3b5acd"
      "#335dce"
    ];
  };

  sunset = {
    title = "Violet to pink sunset";
    name = "Vivid blue, purple and pink";
    url = "https://grabient.com/kcUY3HMc1BMJewFO4ME11PB108w_iMcL56W-o?steps=8&angle=0";
    angle = 0;
    anchors = [
      {
        l = 0.319;
        c = 0.194;
        h = 279.8;
      }
      {
        l = 0.39;
        c = 0.212;
        h = 290.4;
      }
      {
        l = 0.52;
        c = 0.26;
        h = 293.6;
      }
      {
        l = 0.618;
        c = 0.266;
        h = 304.1;
      }
      {
        l = 0.685;
        c = 0.23;
        h = 320;
      }
      {
        l = 0.732;
        c = 0.167;
        h = 353.8;
      }
      {
        l = 0.772;
        c = 0.136;
        h = 379.2;
      }
      {
        l = 0.815;
        c = 0.103;
        h = 368.6;
      }
    ];
    colors = [
      "#2c0090"
      "#4d0baa"
      "#7927ec"
      "#aa46ff"
      "#d55df0"
      "#f677b0"
      "#ff8f92"
      "#fda6b5"
    ];
  };
}
