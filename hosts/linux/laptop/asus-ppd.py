"""Serve power-profiles-daemon's D-Bus API from asusd, so ppd clients (corona) switch asusctl profiles."""

import asyncio

from dbus_fast import BusType, DBusError, ErrorType, PropertyAccess, Variant
from dbus_fast.aio import MessageBus
from dbus_fast.service import ServiceInterface, dbus_property

NAME = "org.freedesktop.UPower.PowerProfiles"
PATH = "/org/freedesktop/UPower/PowerProfiles"

# asusd PlatformProfile: Balanced=0 Performance=1 Quiet=2 LowPower=3 Custom=4 (rog-platform/src/platform.rs)
TO_PPD = {0: "balanced", 1: "performance", 2: "power-saver", 3: "power-saver"}
TO_ASUS = {"power-saver": 2, "balanced": 0, "performance": 1}


def to_ppd(value):
    # Custom has no ppd name
    return TO_PPD.get(value, "balanced")


class PowerProfiles(ServiceInterface):
    def __init__(self, platform):
        super().__init__(NAME)
        self.platform = platform
        self.active = "balanced"
        self.tasks = set()

    @dbus_property()
    def ActiveProfile(self) -> "s":
        return self.active

    @ActiveProfile.setter
    def ActiveProfile(self, profile: "s"):
        if profile not in TO_ASUS:
            raise DBusError(ErrorType.INVALID_ARGS, f"unknown profile {profile}")
        # setters are sync; the new value comes back through asusd's PropertiesChanged
        task = asyncio.get_running_loop().create_task(self.platform.set_platform_profile(TO_ASUS[profile]))
        self.tasks.add(task)
        task.add_done_callback(self.set_done)

    def set_done(self, task):
        self.tasks.discard(task)
        if not task.cancelled() and task.exception():
            print(f"asusd refused profile: {task.exception()}", flush=True)

    @dbus_property(access=PropertyAccess.READ)
    def Profiles(self) -> "aa{sv}":
        return [{"Profile": Variant("s", p), "Driver": Variant("s", "asusd")} for p in TO_ASUS]

    @dbus_property(access=PropertyAccess.READ)
    def PerformanceDegraded(self) -> "s":
        return ""

    def update(self, value):
        # asusd announces every change twice
        if to_ppd(value) != self.active:
            self.active = to_ppd(value)
            self.emit_properties_changed({"ActiveProfile": self.active})


async def main():
    bus = await MessageBus(bus_type=BusType.SYSTEM).connect()
    node = await bus.introspect("xyz.ljones.Asusd", "/xyz/ljones")
    asusd = bus.get_proxy_object("xyz.ljones.Asusd", "/xyz/ljones", node)
    platform = asusd.get_interface("xyz.ljones.Platform")
    service = PowerProfiles(platform)

    def changed(interface, props, _invalidated):
        if interface == "xyz.ljones.Platform" and "PlatformProfile" in props:
            service.update(props["PlatformProfile"].value)

    # subscribe before the first read, so no change slips between them
    asusd.get_interface("org.freedesktop.DBus.Properties").on_properties_changed(changed)
    service.active = to_ppd(await platform.get_platform_profile())
    bus.export(PATH, service)
    await bus.request_name(NAME)
    await bus.wait_for_disconnect()


assert to_ppd(TO_ASUS["power-saver"]) == "power-saver" and to_ppd(4) == "balanced"
asyncio.run(main())
