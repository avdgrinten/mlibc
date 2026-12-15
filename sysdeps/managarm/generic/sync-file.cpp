#include <linux/dma-buf.h>
#include <linux/sync_file.h>
#include <string.h>

#include <bits/ensure.h>
#include <bits/errors.hpp>
#include <mlibc/all-sysdeps.hpp>
#include <mlibc/allocator.hpp>
#include <mlibc/debug.hpp>
#include <mlibc/posix-pipe.hpp>

#include <fs.frigg_bragi.hpp>

namespace mlibc {

namespace {

// Sends a request that is followed by the credentials of credsHandle and parses the reply into resp.
template <typename Request, typename Reply>
int exchangeWithCredentials(HelHandle handle, Request &req, HelHandle credsHandle, Reply &resp)
    CAP_REQUIRES(sysdepAllocatorCapability) {
	managarm::fs::IoctlRequest<SysdepsAllocator> ioctl_req(getSysdepsAllocator());

	auto [offer, send_ioctl_req, send_req, send_creds, recv_resp] = exchangeMsgsSync(
	    handle,
	    helix_ng::offer(
	        helix_ng::sendBragiHeadOnly(ioctl_req, getSysdepsAllocator()),
	        helix_ng::sendBragiHeadOnly(req, getSysdepsAllocator()),
	        helix_ng::imbueCredentials(credsHandle),
	        helix_ng::recvInline()
	    )
	);
	HEL_CHECK(offer.error());
	if (dismissed(send_ioctl_req, send_req, send_creds, recv_resp))
		return ENOTTY;
	HEL_CHECK(send_ioctl_req.error());
	HEL_CHECK(send_req.error());
	HEL_CHECK(send_creds.error());
	HEL_CHECK(recv_resp.error());

	resp.ParseFromArray(recv_resp.data(), recv_resp.length());
	return 0;
}

} // namespace

int ioctl_sync_file(unsigned long request, void *arg, int *result, HelHandle handle)
    CAP_REQUIRES(sysdepAllocatorCapability) {
	switch (request) {
		case SYNC_IOC_MERGE: {
			auto param = reinterpret_cast<sync_merge_data *>(arg);
			if (param->flags || param->pad)
				return EINVAL;

			auto other_handle = getHandleForFd(param->fd2);
			if (!other_handle)
				return ENOENT;

			managarm::fs::SyncFileMergeRequest<SysdepsAllocator> req(getSysdepsAllocator());
			managarm::fs::IoctlRequest<SysdepsAllocator> ioctl_req(getSysdepsAllocator());

			// The server needs our credentials to install the new fd.
			auto [offer, send_ioctl_req, send_req, send_creds, send_other_creds, recv_resp] =
			    exchangeMsgsSync(
			        handle,
			        helix_ng::offer(
			            helix_ng::sendBragiHeadOnly(ioctl_req, getSysdepsAllocator()),
			            helix_ng::sendBragiHeadOnly(req, getSysdepsAllocator()),
			            helix_ng::imbueCredentials(),
			            helix_ng::imbueCredentials(other_handle),
			            helix_ng::recvInline()
			        )
			    );
			HEL_CHECK(offer.error());
			if (dismissed(send_ioctl_req, send_req, send_creds, send_other_creds, recv_resp))
				return ENOTTY;
			HEL_CHECK(send_ioctl_req.error());
			HEL_CHECK(send_req.error());
			HEL_CHECK(send_creds.error());
			HEL_CHECK(send_other_creds.error());
			HEL_CHECK(recv_resp.error());

			managarm::fs::SyncFileMergeReply<SysdepsAllocator> resp(getSysdepsAllocator());
			resp.ParseFromArray(recv_resp.data(), recv_resp.length());
			if (resp.error() != managarm::fs::Errors::SUCCESS)
				return resp.error() | toErrno;

			param->fence = resp.fd();
			*result = 0;
			return 0;
		}
		case SYNC_IOC_FILE_INFO: {
			auto param = reinterpret_cast<sync_file_info *>(arg);
			if (param->flags || param->pad)
				return EINVAL;
			if (param->num_fences && !param->sync_fence_info)
				return EFAULT;

			managarm::fs::SyncFileInfoRequest<SysdepsAllocator> req(getSysdepsAllocator());
			req.set_num_fences(param->num_fences);
			managarm::fs::IoctlRequest<SysdepsAllocator> ioctl_req(getSysdepsAllocator());

			auto infos = reinterpret_cast<sync_fence_info *>(param->sync_fence_info);
			auto [offer, send_ioctl_req, send_req, recv_resp, recv_infos] = exchangeMsgsSync(
			    handle,
			    helix_ng::offer(
			        helix_ng::sendBragiHeadOnly(ioctl_req, getSysdepsAllocator()),
			        helix_ng::sendBragiHeadOnly(req, getSysdepsAllocator()),
			        helix_ng::recvInline(),
			        helix_ng::recvBuffer(infos, param->num_fences * sizeof(sync_fence_info))
			    )
			);
			HEL_CHECK(offer.error());
			if (dismissed(send_ioctl_req, send_req, recv_resp, recv_infos))
				return ENOTTY;
			HEL_CHECK(send_ioctl_req.error());
			HEL_CHECK(send_req.error());
			HEL_CHECK(recv_resp.error());
			if (recv_infos.error() == kHelErrFault)
				return EFAULT;
			HEL_CHECK(recv_infos.error());

			managarm::fs::SyncFileInfoReply<SysdepsAllocator> resp(getSysdepsAllocator());
			resp.ParseFromArray(recv_resp.data(), recv_resp.length());
			if (resp.error() != managarm::fs::Errors::SUCCESS)
				return resp.error() | toErrno;

			// TODO: Linux reports the name that was passed to SYNC_IOC_MERGE (or one derived from the fence).
			memset(param->name, 0, sizeof(param->name));
			param->status = resp.status();
			param->num_fences = resp.num_fences();
			*result = 0;
			return 0;
		}
		case SYNC_IOC_SET_DEADLINE: {
			auto param = reinterpret_cast<sync_set_deadline *>(arg);
			if (param->pad)
				return EINVAL;

			managarm::fs::SyncFileSetDeadlineRequest<SysdepsAllocator> req(getSysdepsAllocator());
			req.set_deadline_ns(param->deadline_ns);
			managarm::fs::IoctlRequest<SysdepsAllocator> ioctl_req(getSysdepsAllocator());

			auto [offer, send_ioctl_req, send_req, recv_resp] = exchangeMsgsSync(
			    handle,
			    helix_ng::offer(
			        helix_ng::sendBragiHeadOnly(ioctl_req, getSysdepsAllocator()),
			        helix_ng::sendBragiHeadOnly(req, getSysdepsAllocator()),
			        helix_ng::recvInline()
			    )
			);
			HEL_CHECK(offer.error());
			if (dismissed(send_ioctl_req, send_req, recv_resp))
				return ENOTTY;
			HEL_CHECK(send_ioctl_req.error());
			HEL_CHECK(send_req.error());
			HEL_CHECK(recv_resp.error());

			managarm::fs::SyncFileSetDeadlineReply<SysdepsAllocator> resp(getSysdepsAllocator());
			resp.ParseFromArray(recv_resp.data(), recv_resp.length());
			if (resp.error() != managarm::fs::Errors::SUCCESS)
				return resp.error() | toErrno;
			*result = 0;
			return 0;
		}
	}

	mlibc::infoLogger() << "mlibc: Unexpected sync_file ioctl with number: 0x"
	                    << frg::hex_fmt(_IOC_NR(request))
	                    << " (raw request: " << frg::hex_fmt(request) << ")" << frg::endlog;
	return ENOTTY;
}

int ioctl_dma_buf(unsigned long request, void *arg, int *result, HelHandle handle)
    CAP_REQUIRES(sysdepAllocatorCapability) {
	switch (request) {
		case DMA_BUF_IOCTL_SYNC: {
			auto param = reinterpret_cast<dma_buf_sync *>(arg);
			if (param->flags & ~DMA_BUF_SYNC_VALID_FLAGS_MASK)
				return EINVAL;

			// Mappings of dma-bufs are cache-coherent, so there is nothing to flush.
			*result = 0;
			return 0;
		}
		case DMA_BUF_IOCTL_EXPORT_SYNC_FILE: {
			auto param = reinterpret_cast<dma_buf_export_sync_file *>(arg);

			managarm::fs::DmaBufExportSyncFileRequest<SysdepsAllocator> req(getSysdepsAllocator());
			req.set_flags(param->flags);

			// The server needs our credentials to install the new fd.
			managarm::fs::DmaBufExportSyncFileReply<SysdepsAllocator> resp(getSysdepsAllocator());
			if (auto e = exchangeWithCredentials(handle, req, kHelThisThread, resp); e)
				return e;
			if (resp.error() != managarm::fs::Errors::SUCCESS)
				return resp.error() | toErrno;

			param->fd = resp.fd();
			*result = 0;
			return 0;
		}
		case DMA_BUF_IOCTL_IMPORT_SYNC_FILE: {
			auto param = reinterpret_cast<dma_buf_import_sync_file *>(arg);

			auto sync_file_handle = getHandleForFd(param->fd);
			if (!sync_file_handle)
				return EINVAL;

			managarm::fs::DmaBufImportSyncFileRequest<SysdepsAllocator> req(getSysdepsAllocator());
			req.set_flags(param->flags);

			managarm::fs::DmaBufImportSyncFileReply<SysdepsAllocator> resp(getSysdepsAllocator());
			if (auto e = exchangeWithCredentials(handle, req, sync_file_handle, resp); e)
				return e;
			if (resp.error() != managarm::fs::Errors::SUCCESS)
				return resp.error() | toErrno;

			*result = 0;
			return 0;
		}
	}

	mlibc::infoLogger() << "mlibc: Unexpected dma-buf ioctl with number: 0x"
	                    << frg::hex_fmt(_IOC_NR(request))
	                    << " (raw request: " << frg::hex_fmt(request) << ")" << frg::endlog;
	return ENOTTY;
}

} // namespace mlibc
