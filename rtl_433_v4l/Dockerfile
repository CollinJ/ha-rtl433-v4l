ARG BUILD_FROM=ghcr.io/home-assistant/amd64-base:3.21
FROM ${BUILD_FROM} AS builder

ENV LANG=C.UTF-8

RUN apk add --no-cache \
    build-base \
    cmake \
    git \
    libusb-dev \
    openssl-dev \
    pkgconfig

WORKDIR /build

# Build official RTL-SDR Blog driver (V1.4.1 adds RTL-SDR Blog V4L / R828S support)
ARG RTLSDR_BLOG_TAG=V1.4.1
RUN git clone --depth 1 --branch "${RTLSDR_BLOG_TAG}" https://github.com/rtlsdrblog/rtl-sdr-blog.git \
    && mkdir -p rtl-sdr-blog/build \
    && cd rtl-sdr-blog/build \
    && cmake .. \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
        -DINSTALL_UDEV_RULES=OFF \
        -DDETACH_KERNEL_DRIVER=ON \
    && make -j"$(nproc)" \
    && make install \
    && make DESTDIR=/build/root install

# Build rtl_433 linked against the freshly built RTL-SDR Blog librtlsdr
ARG RTL433_TAG=25.12
RUN git clone --depth 1 --branch "${RTL433_TAG}" https://github.com/merbanan/rtl_433.git \
    && mkdir -p rtl_433/build \
    && cd rtl_433/build \
    && cmake .. \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DENABLE_RTLSDR=ON \
        -DENABLE_SOAPYSDR=OFF \
    && make -j"$(nproc)" \
    && make DESTDIR=/build/root install

FROM ${BUILD_FROM}

ENV LANG=C.UTF-8

RUN apk add --no-cache \
    libusb \
    openssl

COPY --from=builder /build/root/ /

COPY run.sh /run.sh
RUN sed -i 's/\r$//' /run.sh && chmod a+x /run.sh

CMD [ "/run.sh" ]
