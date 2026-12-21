// Windows, Linux: nothing here that can vibrate. Controllers belong to GameMaker (gamepad_set_vibration) or GMSDLGamepad
#include "../core/ghp_engine.h"
namespace ghp { std::shared_ptr<Device> make_device() { return std::make_shared<NoDevice>(); } }
